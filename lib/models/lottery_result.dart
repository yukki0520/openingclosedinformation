enum PrizeRank {
  first('1等'),
  second('2等'),
  third('3等'),
  fourth('4等'),
  fifth('5等'),
  sixth('6等'),
  special('特別賞');

  const PrizeRank(this.label);

  final String label;
}

enum LotteryGroupMode {
  number('組番号 (01〜200)'),
  lastDigit('組の下一桁'),
  none('組なし');

  const LotteryGroupMode(this.label);

  final String label;
}

class LotteryResult {
  LotteryResult({
    required this.rank,
    required this.groupMode,
    required this.group,
    required this.trailingDigits,
    required List<String> numbers,
  }) : numbers = List.unmodifiable(numbers);

  factory LotteryResult.initial() {
    return LotteryResult(
      rank: PrizeRank.first,
      groupMode: LotteryGroupMode.number,
      group: 1,
      trailingDigits: 6,
      numbers: const [''],
    );
  }

  static const supportedTrailingDigits = [1, 2, 3, 4, 6];
  static const minNumberCount = 1;
  static const maxNumberCount = 10;

  final PrizeRank rank;
  final LotteryGroupMode groupMode;

  // For groupMode.number this is 1-200; for lastDigit it is 0-9.
  // A group-less result stores zero and ignores this value.
  final int group;
  final int trailingDigits;
  final List<String> numbers;

  bool get isValid =>
      (switch (groupMode) {
            LotteryGroupMode.number => group >= 1 && group <= 200,
            LotteryGroupMode.lastDigit => group >= 0 && group <= 9,
            LotteryGroupMode.none => group == 0,
          }) &&
      supportedTrailingDigits.contains(trailingDigits) &&
      numbers.length >= minNumberCount &&
      numbers.length <= maxNumberCount &&
      numbers.every(
        (number) =>
            number.isEmpty ||
            (number.length <= trailingDigits &&
                RegExp(r'^\d+$').hasMatch(number)),
      );

  bool get isComplete =>
      isValid && numbers.every((number) => number.length == trailingDigits);

  String get groupLabel => switch (groupMode) {
        LotteryGroupMode.number => '${group.toString().padLeft(2, '0')}組',
        LotteryGroupMode.lastDigit => '組の下一桁: $group',
        LotteryGroupMode.none => '組なし',
      };

  Map<String, Object?> toJson() => {
        'rank': rank.name,
        'groupMode': groupMode.name,
        'group': group,
        'trailingDigits': trailingDigits,
        'numbers': numbers,
      };

  factory LotteryResult.fromJson(Map<String, dynamic> json) {
    final rankName = json['rank'];
    final groupModeName = json['groupMode'];
    final group = json['group'];
    final trailingDigits = json['trailingDigits'];
    final rawNumbers = json['numbers'];
    if (rankName is! String ||
        groupModeName is! String ||
        group is! int ||
        trailingDigits is! int ||
        rawNumbers is! List ||
        rawNumbers.any((number) => number is! String)) {
      throw const FormatException('Invalid lottery result data');
    }

    final rank = PrizeRank.values.where((value) => value.name == rankName);
    final groupMode =
        LotteryGroupMode.values.where((value) => value.name == groupModeName);
    if (rank.isEmpty || groupMode.isEmpty) {
      throw const FormatException('Unknown lottery result option');
    }

    final result = LotteryResult(
      rank: rank.first,
      groupMode: groupMode.first,
      group: group,
      trailingDigits: trailingDigits,
      numbers: List<String>.from(rawNumbers),
    );
    if (!result.isValid) {
      throw const FormatException('Invalid lottery result values');
    }
    return result;
  }

  LotteryResult copyWith({
    PrizeRank? rank,
    LotteryGroupMode? groupMode,
    int? group,
    int? trailingDigits,
    List<String>? numbers,
  }) {
    return LotteryResult(
      rank: rank ?? this.rank,
      groupMode: groupMode ?? this.groupMode,
      group: group ?? this.group,
      trailingDigits: trailingDigits ?? this.trailingDigits,
      numbers: numbers ?? this.numbers,
    );
  }
}
