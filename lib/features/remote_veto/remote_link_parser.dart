import 'remote_room_repository.dart';

abstract final class RemoteLinkParser {
  static String? extractRoomCodeFromUri(Uri uri) {
    final queryRoom = uri.queryParameters['room'] ?? uri.queryParameters['r'];
    if (queryRoom != null) {
      final normalized = normalizeRoomCode(queryRoom);
      if (normalized.length >= 4) return normalized;
    }

    final fromPath = extractRoomCodeFromRoute(uri.path);
    if (fromPath != null) return fromPath;

    if (uri.fragment.isNotEmpty) {
      final fromFragment = extractRoomCodeFromRoute(uri.fragment);
      if (fromFragment != null) return fromFragment;
    }
    return null;
  }

  static String? extractRoomCodeFromRoute(String? rawRoute) {
    if (rawRoute == null || rawRoute.trim().isEmpty) return null;
    final cleaned = rawRoute.trim().replaceFirst(RegExp(r'^#+'), '');
    final uri = Uri.tryParse(cleaned);
    if (uri != null) {
      final queryRoom = uri.queryParameters['room'] ?? uri.queryParameters['r'];
      if (queryRoom != null) {
        final normalized = normalizeRoomCode(queryRoom);
        if (normalized.length >= 4) return normalized;
      }
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segments.length >= 2 &&
          (segments[0].toLowerCase() == 'r' ||
              segments[0].toLowerCase() == 'room')) {
        final code = normalizeRoomCode(segments[1]);
        if (code.length >= 4) return code;
      }
    }
    return null;
  }

  static String? extractFromUserInput(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final parsedUri = Uri.tryParse(trimmed);
    if (parsedUri != null && (parsedUri.hasScheme || trimmed.contains('/'))) {
      final extracted = extractRoomCodeFromUri(parsedUri);
      if (extracted != null) return extracted;
    }

    final directCode = normalizeRoomCode(trimmed);
    if (directCode.length >= 4 && directCode.length <= 10) {
      return directCode;
    }
    return null;
  }
}
