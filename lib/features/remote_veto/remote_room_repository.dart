import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';
import 'remote_room_models.dart';

class RemoteRoomException implements Exception {
  const RemoteRoomException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class RemoteRoomRepository {
  bool get isAvailable;

  String? get currentUserId;

  Future<String> ensureUserId();

  Future<RemoteRoom> createRoom({
    required DecisionDeck deck,
    required List<DecisionOption> options,
    required String hostName,
    required int maxVetoesPerUser,
    int? targetParticipants,
  });

  Future<RemoteRoom?> fetchRoom(String code);

  Stream<RemoteRoom?> watchRoom(String code);

  Future<void> submitVote({
    required String code,
    required String displayName,
    required List<String> vetoedOptionIds,
  });

  Future<void> revealRoom({
    required String code,
    String? winnerOptionId,
  });
}

String generateRoomCode({Random? random}) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rng = random ?? Random.secure();
  return List.generate(
    6,
    (_) => alphabet[rng.nextInt(alphabet.length)],
  ).join();
}

String normalizeRoomCode(String raw) {
  return raw.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
}

class FirestoreRemoteRoomRepository implements RemoteRoomRepository {
  FirestoreRemoteRoomRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection('rooms');

  @override
  bool get isAvailable => true;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Future<String> ensureUserId() async {
    final existing = _auth.currentUser;
    if (existing != null) return existing.uid;
    try {
      final credential = await _auth.signInAnonymously();
      final uid = credential.user?.uid;
      if (uid == null || uid.isEmpty) {
        throw const RemoteRoomException(
          'Gagal menyiapkan sesi tamu otomatis. Coba lagi sebentar.',
        );
      }
      return uid;
    } on FirebaseAuthException catch (e) {
      throw RemoteRoomException(
        'Autentikasi anonim gagal (${e.code}). Pastikan Anonymous Auth aktif di Firebase Console.',
      );
    }
  }

  @override
  Future<RemoteRoom> createRoom({
    required DecisionDeck deck,
    required List<DecisionOption> options,
    required String hostName,
    required int maxVetoesPerUser,
    int? targetParticipants,
  }) async {
    if (options.length < 2) {
      throw const RemoteRoomException(
        'Minimal 2 opsi diperlukan untuk membuat Room Remote.',
      );
    }

    final uid = await ensureUserId();
    final now = DateTime.now();
    final expiresAt = now.add(RemoteRoom.defaultLifetime);
    final sanitizedName =
        hostName.trim().isEmpty ? 'Host' : hostName.trim();

    String code = generateRoomCode();
    for (var attempt = 0; attempt < 4; attempt++) {
      final existing = await _rooms.doc(code).get();
      if (!existing.exists) break;
      code = generateRoomCode();
    }

    final room = RemoteRoom(
      code: code,
      hostUid: uid,
      hostName: sanitizedName,
      deckId: deck.id,
      deckTitle: deck.title,
      categoryTag: deck.categoryTag,
      options: List<DecisionOption>.unmodifiable(options),
      maxVetoesPerUser: maxVetoesPerUser.clamp(1, options.length - 1),
      targetParticipants: targetParticipants,
      status: RemoteRoomStatus.open,
      createdAt: now,
      expiresAt: expiresAt,
    );

    final payload = room.toJson()
      ..['createdAt'] = Timestamp.fromDate(now)
      ..['expiresAt'] = Timestamp.fromDate(expiresAt);

    await _rooms.doc(code).set(payload);
    return room;
  }

  @override
  Future<RemoteRoom?> fetchRoom(String rawCode) async {
    final code = normalizeRoomCode(rawCode);
    if (code.isEmpty) return null;
    await ensureUserId();
    final doc = await _rooms.doc(code).get();
    if (!doc.exists || doc.data() == null) return null;

    final votesSnapshot = await _rooms.doc(code).collection('votes').get();
    final votes = votesSnapshot.docs
        .map((d) => RemoteVote.fromJson(d.data(), fallbackUid: d.id))
        .toList();
    return RemoteRoom.fromJson(
      doc.data()!,
      fallbackCode: code,
      votes: votes,
    );
  }

  @override
  Stream<RemoteRoom?> watchRoom(String rawCode) {
    final code = normalizeRoomCode(rawCode);
    if (code.isEmpty) return Stream<RemoteRoom?>.value(null);

    late StreamController<RemoteRoom?> controller;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? roomSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? votesSub;

    Map<String, dynamic>? latestRoomData;
    bool roomChecked = false;
    List<RemoteVote> latestVotes = const [];

    void emitCombined() {
      if (controller.isClosed || !roomChecked) return;
      if (latestRoomData == null) {
        controller.add(null);
        return;
      }
      controller.add(
        RemoteRoom.fromJson(
          latestRoomData!,
          fallbackCode: code,
          votes: latestVotes,
        ),
      );
    }

    controller = StreamController<RemoteRoom?>.broadcast(
      onListen: () async {
        try {
          await ensureUserId();
        } catch (error, stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
          return;
        }
        if (controller.isClosed) return;

        roomSub = _rooms.doc(code).snapshots().listen(
          (snapshot) {
            roomChecked = true;
            latestRoomData = snapshot.exists ? snapshot.data() : null;
            emitCombined();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
        );

        votesSub = _rooms.doc(code).collection('votes').snapshots().listen(
          (snapshot) {
            latestVotes = snapshot.docs
                .map((d) => RemoteVote.fromJson(d.data(), fallbackUid: d.id))
                .toList()
              ..sort((a, b) => a.submittedAt.compareTo(b.submittedAt));
            emitCombined();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
        );
      },
      onCancel: () async {
        await roomSub?.cancel();
        await votesSub?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> submitVote({
    required String code,
    required String displayName,
    required List<String> vetoedOptionIds,
  }) async {
    final normalized = normalizeRoomCode(code);
    final uid = await ensureUserId();
    final now = DateTime.now();
    final vote = RemoteVote(
      uid: uid,
      displayName: displayName.trim().isEmpty ? 'Tamu' : displayName.trim(),
      vetoedOptionIds: List<String>.unmodifiable(vetoedOptionIds.toSet()),
      submittedAt: now,
    );

    final payload = vote.toJson()
      ..['submittedAt'] = Timestamp.fromDate(now);

    await _rooms
        .doc(normalized)
        .collection('votes')
        .doc(uid)
        .set(payload);
  }

  @override
  Future<void> revealRoom({
    required String code,
    String? winnerOptionId,
  }) async {
    final normalized = normalizeRoomCode(code);
    await ensureUserId();
    await _rooms.doc(normalized).update({
      'status': RemoteRoomStatus.revealed.name,
      'winnerOptionId': ?winnerOptionId,
    });
  }
}

class InMemoryRemoteRoomRepository implements RemoteRoomRepository {
  InMemoryRemoteRoomRepository({String initialUid = 'host_local'})
      : _currentUid = initialUid;

  String _currentUid;
  final Map<String, RemoteRoom> _rooms = {};
  final Map<String, StreamController<RemoteRoom?>> _controllers = {};

  @override
  bool get isAvailable => true;

  @override
  String? get currentUserId => _currentUid;

  void setCurrentUser(String uid) {
    _currentUid = uid;
  }

  void seedRoom(RemoteRoom room) {
    final code = normalizeRoomCode(room.code);
    _rooms[code] = room.copyWith(code: code);
    _emit(code);
  }

  StreamController<RemoteRoom?> _controllerFor(String code) {
    return _controllers.putIfAbsent(
      code,
      () => StreamController<RemoteRoom?>.broadcast(),
    );
  }

  void _emit(String code) {
    final controller = _controllers[code];
    if (controller != null && !controller.isClosed) {
      controller.add(_rooms[code]);
    }
  }

  @override
  Future<String> ensureUserId() async => _currentUid;

  @override
  Future<RemoteRoom> createRoom({
    required DecisionDeck deck,
    required List<DecisionOption> options,
    required String hostName,
    required int maxVetoesPerUser,
    int? targetParticipants,
  }) async {
    if (options.length < 2) {
      throw const RemoteRoomException(
        'Minimal 2 opsi diperlukan untuk membuat Room Remote.',
      );
    }

    final now = DateTime.now();
    final code = generateRoomCode();
    final room = RemoteRoom(
      code: code,
      hostUid: _currentUid,
      hostName: hostName.trim().isEmpty ? 'Host' : hostName.trim(),
      deckId: deck.id,
      deckTitle: deck.title,
      categoryTag: deck.categoryTag,
      options: List<DecisionOption>.unmodifiable(options),
      maxVetoesPerUser: maxVetoesPerUser.clamp(1, options.length - 1),
      targetParticipants: targetParticipants,
      status: RemoteRoomStatus.open,
      createdAt: now,
      expiresAt: now.add(RemoteRoom.defaultLifetime),
    );
    _rooms[code] = room;
    _emit(code);
    return room;
  }

  @override
  Future<RemoteRoom?> fetchRoom(String rawCode) async {
    return _rooms[normalizeRoomCode(rawCode)];
  }

  @override
  Stream<RemoteRoom?> watchRoom(String rawCode) {
    final code = normalizeRoomCode(rawCode);
    late StreamController<RemoteRoom?> out;
    StreamSubscription<RemoteRoom?>? sub;

    out = StreamController<RemoteRoom?>.broadcast(
      onListen: () {
        out.add(_rooms[code]);
        sub = _controllerFor(code).stream.listen(out.add);
      },
      onCancel: () async {
        await sub?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Future<void> submitVote({
    required String code,
    required String displayName,
    required List<String> vetoedOptionIds,
  }) async {
    final normalized = normalizeRoomCode(code);
    final room = _rooms[normalized];
    if (room == null) {
      throw const RemoteRoomException('Room tidak ditemukan.');
    }
    if (room.isExpired()) {
      throw const RemoteRoomException('Room ini sudah kedaluwarsa (> 24 jam).');
    }
    if (room.status != RemoteRoomStatus.open) {
      throw const RemoteRoomException('Voting pada room ini sudah ditutup.');
    }
    final uniqueIds = vetoedOptionIds.toSet().toList();
    if (uniqueIds.length > room.maxVetoesPerUser) {
      throw RemoteRoomException(
        'Maksimal ${room.maxVetoesPerUser} opsi yang boleh dicoret.',
      );
    }

    final vote = RemoteVote(
      uid: _currentUid,
      displayName: displayName.trim().isEmpty ? 'Tamu' : displayName.trim(),
      vetoedOptionIds: List<String>.unmodifiable(uniqueIds),
      submittedAt: DateTime.now(),
    );

    final updatedVotes = [
      ...room.votes.where((v) => v.uid != _currentUid),
      vote,
    ];
    _rooms[normalized] = room.copyWith(votes: updatedVotes);
    _emit(normalized);
  }

  @override
  Future<void> revealRoom({
    required String code,
    String? winnerOptionId,
  }) async {
    final normalized = normalizeRoomCode(code);
    final room = _rooms[normalized];
    if (room == null) {
      throw const RemoteRoomException('Room tidak ditemukan.');
    }
    _rooms[normalized] = room.copyWith(
      status: RemoteRoomStatus.revealed,
      winnerOptionId: winnerOptionId,
    );
    _emit(normalized);
  }
}

class UnavailableRemoteRoomRepository implements RemoteRoomRepository {
  const UnavailableRemoteRoomRepository([
    this.reason =
        'Mode Veto Remote membutuhkan koneksi internet & konfigurasi Firebase.',
  ]);

  final String reason;

  @override
  bool get isAvailable => false;

  @override
  String? get currentUserId => null;

  @override
  Future<String> ensureUserId() async => throw RemoteRoomException(reason);

  @override
  Future<RemoteRoom> createRoom({
    required DecisionDeck deck,
    required List<DecisionOption> options,
    required String hostName,
    required int maxVetoesPerUser,
    int? targetParticipants,
  }) async =>
      throw RemoteRoomException(reason);

  @override
  Future<RemoteRoom?> fetchRoom(String code) async =>
      throw RemoteRoomException(reason);

  @override
  Stream<RemoteRoom?> watchRoom(String code) =>
      Stream<RemoteRoom?>.error(RemoteRoomException(reason));

  @override
  Future<void> submitVote({
    required String code,
    required String displayName,
    required List<String> vetoedOptionIds,
  }) async =>
      throw RemoteRoomException(reason);

  @override
  Future<void> revealRoom({
    required String code,
    String? winnerOptionId,
  }) async =>
      throw RemoteRoomException(reason);
}
