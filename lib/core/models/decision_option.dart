enum EnergyLevel {
  low('Santai', 'LOW'),
  medium('Normal', 'MID'),
  high('Gaspol', 'HIGH');

  const EnergyLevel(this.label, this.shortCode);
  final String label;
  final String shortCode;

  static EnergyLevel fromName(String? value) {
    return EnergyLevel.values.firstWhere(
      (item) => item.name == value,
      orElse: () => EnergyLevel.medium,
    );
  }
}

enum BudgetTier {
  hemat('Hemat', 'RP'),
  sedang('Sedang', 'RP+'),
  bebas('Bebas', 'RP++');

  const BudgetTier(this.label, this.shortCode);
  final String label;
  final String shortCode;

  static BudgetTier fromName(String? value) {
    return BudgetTier.values.firstWhere(
      (item) => item.name == value,
      orElse: () => BudgetTier.sedang,
    );
  }
}

enum TimeSlot {
  quick('< 15 mnt', '15M'),
  halfHour('30 mnt', '30M'),
  long('1 jam+', '1H+');

  const TimeSlot(this.label, this.shortCode);
  final String label;
  final String shortCode;

  static TimeSlot fromName(String? value) {
    return TimeSlot.values.firstWhere(
      (item) => item.name == value,
      orElse: () => TimeSlot.halfHour,
    );
  }
}

class DecisionOption {
  const DecisionOption({
    required this.id,
    required this.title,
    this.note = '',
    this.energy = EnergyLevel.medium,
    this.budget = BudgetTier.sedang,
    this.timeSlot = TimeSlot.halfHour,
    this.lastPickedAt,
  });

  final String id;
  final String title;
  final String note;
  final EnergyLevel energy;
  final BudgetTier budget;
  final TimeSlot timeSlot;
  final DateTime? lastPickedAt;

  static const Duration defaultCooldown = Duration(days: 3);

  bool isOnCooldown({
    DateTime? now,
    Duration cooldown = defaultCooldown,
  }) {
    final picked = lastPickedAt;
    if (picked == null) return false;
    final reference = now ?? DateTime.now();
    return reference.difference(picked) < cooldown;
  }

  int remainingCooldownDays({
    DateTime? now,
    Duration cooldown = defaultCooldown,
  }) {
    final picked = lastPickedAt;
    if (picked == null) return 0;
    final reference = now ?? DateTime.now();
    final elapsed = reference.difference(picked);
    if (elapsed >= cooldown) return 0;
    final remainingHours = (cooldown - elapsed).inHours;
    return (remainingHours / 24).ceil().clamp(1, cooldown.inDays);
  }

  DecisionOption copyWith({
    String? id,
    String? title,
    String? note,
    EnergyLevel? energy,
    BudgetTier? budget,
    TimeSlot? timeSlot,
    DateTime? lastPickedAt,
    bool clearLastPickedAt = false,
  }) {
    return DecisionOption(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      energy: energy ?? this.energy,
      budget: budget ?? this.budget,
      timeSlot: timeSlot ?? this.timeSlot,
      lastPickedAt:
          clearLastPickedAt ? null : (lastPickedAt ?? this.lastPickedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'energy': energy.name,
        'budget': budget.name,
        'timeSlot': timeSlot.name,
        'lastPickedAt': lastPickedAt?.toIso8601String(),
      };

  factory DecisionOption.fromJson(Map<String, dynamic> json) {
    final rawDate = json['lastPickedAt'] as String?;
    return DecisionOption(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      note: json['note'] as String? ?? '',
      energy: EnergyLevel.fromName(json['energy'] as String?),
      budget: BudgetTier.fromName(json['budget'] as String?),
      timeSlot: TimeSlot.fromName(json['timeSlot'] as String?),
      lastPickedAt: rawDate != null ? DateTime.tryParse(rawDate) : null,
    );
  }
}
