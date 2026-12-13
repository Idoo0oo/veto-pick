enum DecisionMode {
  vetoGroup('VETO BARENG'),
  soloBracket('PILIH SENDIRI');

  const DecisionMode(this.badge);
  final String badge;

  static DecisionMode fromName(String? value) {
    return DecisionMode.values.firstWhere(
      (item) => item.name == value,
      orElse: () => DecisionMode.vetoGroup,
    );
  }
}

class DecisionRecord {
  const DecisionRecord({
    required this.id,
    required this.deckId,
    required this.deckTitle,
    required this.optionId,
    required this.optionTitle,
    required this.mode,
    required this.eliminatedCount,
    required this.playerCount,
    required this.decidedAt,
  });

  final String id;
  final String deckId;
  final String deckTitle;
  final String optionId;
  final String optionTitle;
  final DecisionMode mode;
  final int eliminatedCount;
  final int playerCount;
  final DateTime decidedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'deckId': deckId,
        'deckTitle': deckTitle,
        'optionId': optionId,
        'optionTitle': optionTitle,
        'mode': mode.name,
        'eliminatedCount': eliminatedCount,
        'playerCount': playerCount,
        'decidedAt': decidedAt.toIso8601String(),
      };

  factory DecisionRecord.fromJson(Map<String, dynamic> json) {
    return DecisionRecord(
      id: json['id'] as String? ?? '',
      deckId: json['deckId'] as String? ?? '',
      deckTitle: json['deckTitle'] as String? ?? '',
      optionId: json['optionId'] as String? ?? '',
      optionTitle: json['optionTitle'] as String? ?? '',
      mode: DecisionMode.fromName(json['mode'] as String?),
      eliminatedCount: json['eliminatedCount'] as int? ?? 0,
      playerCount: json['playerCount'] as int? ?? 1,
      decidedAt: DateTime.tryParse(json['decidedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
