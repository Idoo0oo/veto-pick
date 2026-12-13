import 'decision_option.dart';

class DecisionDeck {
  const DecisionDeck({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryTag,
    required this.iconKey,
    required this.options,
    this.isStarter = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryTag;
  final String iconKey;
  final List<DecisionOption> options;
  final bool isStarter;

  List<DecisionOption> eligibleOptions({
    bool respectCooldown = true,
    DateTime? now,
  }) {
    if (!respectCooldown) return List<DecisionOption>.unmodifiable(options);
    final fresh = options
        .where((option) => !option.isOnCooldown(now: now))
        .toList();
    if (fresh.length >= 2) return List<DecisionOption>.unmodifiable(fresh);
    return List<DecisionOption>.unmodifiable(options);
  }

  int cooldownCount({DateTime? now}) {
    return options.where((option) => option.isOnCooldown(now: now)).length;
  }

  DecisionDeck copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? categoryTag,
    String? iconKey,
    List<DecisionOption>? options,
    bool? isStarter,
  }) {
    return DecisionDeck(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      categoryTag: categoryTag ?? this.categoryTag,
      iconKey: iconKey ?? this.iconKey,
      options: options ?? this.options,
      isStarter: isStarter ?? this.isStarter,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'categoryTag': categoryTag,
        'iconKey': iconKey,
        'isStarter': isStarter,
        'options': options.map((option) => option.toJson()).toList(),
      };

  factory DecisionDeck.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? const []);
    return DecisionDeck(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      categoryTag: json['categoryTag'] as String? ?? 'CUSTOM',
      iconKey: json['iconKey'] as String? ?? 'layers',
      isStarter: json['isStarter'] as bool? ?? false,
      options: rawOptions
          .whereType<Map<String, dynamic>>()
          .map(DecisionOption.fromJson)
          .toList(),
    );
  }
}
