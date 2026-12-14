import '../../core/models/decision_option.dart';

enum RemoteRoomStatus {
  open,
  revealed;

  static RemoteRoomStatus fromName(String? value) {
    return RemoteRoomStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => RemoteRoomStatus.open,
    );
  }
}

class RemoteVote {
  const RemoteVote({
    required this.uid,
    required this.displayName,
    required this.vetoedOptionIds,
    required this.submittedAt,
  });

  final String uid;
  final String displayName;
  final List<String> vetoedOptionIds;
  final DateTime submittedAt;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'vetoedOptionIds': vetoedOptionIds,
        'submittedAt': submittedAt.toIso8601String(),
      };

  factory RemoteVote.fromJson(Map<String, dynamic> json, {String? fallbackUid}) {
    final rawIds = (json['vetoedOptionIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();
    return RemoteVote(
      uid: (json['uid'] as String?) ?? fallbackUid ?? '',
      displayName: (json['displayName'] as String?)?.trim().isNotEmpty == true
          ? (json['displayName'] as String).trim()
          : 'Tamu',
      vetoedOptionIds: List<String>.unmodifiable(rawIds),
      submittedAt: _parseDateTime(json['submittedAt']),
    );
  }
}

class RemoteRoom {
  const RemoteRoom({
    required this.code,
    required this.hostUid,
    required this.hostName,
    required this.deckId,
    required this.deckTitle,
    required this.categoryTag,
    required this.options,
    required this.maxVetoesPerUser,
    this.targetParticipants,
    required this.status,
    this.winnerOptionId,
    required this.createdAt,
    required this.expiresAt,
    this.votes = const [],
  });

  static const String defaultWebBaseUrl = 'https://vetopick-app.web.app';
  static const Duration defaultLifetime = Duration(hours: 24);

  final String code;
  final String hostUid;
  final String hostName;
  final String deckId;
  final String deckTitle;
  final String categoryTag;
  final List<DecisionOption> options;
  final int maxVetoesPerUser;
  final int? targetParticipants;
  final RemoteRoomStatus status;
  final String? winnerOptionId;
  final DateTime createdAt;
  final DateTime expiresAt;
  final List<RemoteVote> votes;

  bool isExpired({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return reference.isAfter(expiresAt);
  }

  bool isHost(String? uid) => uid != null && uid.isNotEmpty && uid == hostUid;

  RemoteVote? voteFor(String? uid) {
    if (uid == null || uid.isEmpty) return null;
    for (final vote in votes) {
      if (vote.uid == uid) return vote;
    }
    return null;
  }

  DecisionOption? get winnerOption {
    final targetId = winnerOptionId;
    if (targetId == null || targetId.isEmpty) return null;
    for (final option in options) {
      if (option.id == targetId) return option;
    }
    return null;
  }

  String shareUrl({String? baseUrl}) {
    final rawBase = (baseUrl ?? defaultWebBaseUrl).trim();
    final normalized = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    return '$normalized/#/r/$code';
  }

  RemoteRoom copyWith({
    String? code,
    String? hostUid,
    String? hostName,
    String? deckId,
    String? deckTitle,
    String? categoryTag,
    List<DecisionOption>? options,
    int? maxVetoesPerUser,
    int? targetParticipants,
    RemoteRoomStatus? status,
    String? winnerOptionId,
    DateTime? createdAt,
    DateTime? expiresAt,
    List<RemoteVote>? votes,
  }) {
    return RemoteRoom(
      code: code ?? this.code,
      hostUid: hostUid ?? this.hostUid,
      hostName: hostName ?? this.hostName,
      deckId: deckId ?? this.deckId,
      deckTitle: deckTitle ?? this.deckTitle,
      categoryTag: categoryTag ?? this.categoryTag,
      options: options ?? this.options,
      maxVetoesPerUser: maxVetoesPerUser ?? this.maxVetoesPerUser,
      targetParticipants: targetParticipants ?? this.targetParticipants,
      status: status ?? this.status,
      winnerOptionId: winnerOptionId ?? this.winnerOptionId,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      votes: votes ?? this.votes,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'hostUid': hostUid,
        'hostName': hostName,
        'deckId': deckId,
        'deckTitle': deckTitle,
        'categoryTag': categoryTag,
        'options': options.map((option) => option.toJson()).toList(),
        'maxVetoesPerUser': maxVetoesPerUser,
        'targetParticipants': targetParticipants,
        'status': status.name,
        'winnerOptionId': winnerOptionId,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory RemoteRoom.fromJson(
    Map<String, dynamic> json, {
    String? fallbackCode,
    List<RemoteVote> votes = const [],
  }) {
    final rawOptions = (json['options'] as List<dynamic>? ?? const []);
    return RemoteRoom(
      code: (json['code'] as String?) ?? fallbackCode ?? '',
      hostUid: json['hostUid'] as String? ?? '',
      hostName: json['hostName'] as String? ?? 'Host',
      deckId: json['deckId'] as String? ?? '',
      deckTitle: json['deckTitle'] as String? ?? 'Veto Remote',
      categoryTag: json['categoryTag'] as String? ?? 'REMOTE',
      options: rawOptions
          .whereType<Map<String, dynamic>>()
          .map(DecisionOption.fromJson)
          .toList(),
      maxVetoesPerUser: (json['maxVetoesPerUser'] as num?)?.toInt() ?? 1,
      targetParticipants: (json['targetParticipants'] as num?)?.toInt(),
      status: RemoteRoomStatus.fromName(json['status'] as String?),
      winnerOptionId: json['winnerOptionId'] as String?,
      createdAt: _parseDateTime(json['createdAt']),
      expiresAt: _parseDateTime(
        json['expiresAt'],
        fallback: DateTime.now().add(defaultLifetime),
      ),
      votes: List<RemoteVote>.unmodifiable(votes),
    );
  }
}

DateTime _parseDateTime(Object? raw, {DateTime? fallback}) {
  if (raw is DateTime) return raw;
  if (raw is String) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;
  }
  // Support Firestore Timestamp without importing cloud_firestore in pure models.
  if (raw != null) {
    try {
      final dynamic dyn = raw;
      final dynamic converted = dyn.toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      // Ignore and use fallback.
    }
  }
  return fallback ?? DateTime.now();
}
