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

class LotteryResult {
  LotteryResult({
    required this.rank,
    required this.group,
    required this.trailingDigits,
    required List<String> numbers,
  }) : numbers = List.unmodifiable(numbers);

  factory LotteryResult.initial() {
    return LotteryResult(
      rank: PrizeRank.first,
      group: 1,
      trailingDigits: 6,
      numbers: const [''],
    );
  }

  static const supportedTrailingDigits = [1, 2, 3, 4, 6];
  static const minNumberCount = 1;
  static const maxNumberCount = 10;

  final PrizeRank rank;
  final int group;
  final int trailingDigits;
  final List<String> numbers;

  bool get isValid =>
      group >= 1 &&
      group <= 200 &&
      supportedTrailingDigits.contains(trailingDigits) &&
      numbers.length >= minNumberCount &&
      numbers.length <= maxNumberCount &&
      numbers.every(
        (number) =>
            number.isEmpty ||
            (number.length == trailingDigits &&
                RegExp(r'^\d+$').hasMatch(number)),
      );

  LotteryResult copyWith({
    PrizeRank? rank,
    int? group,
    int? trailingDigits,
    List<String>? numbers,
  }) {
    return LotteryResult(
      rank: rank ?? this.rank,
      group: group ?? this.group,
      trailingDigits: trailingDigits ?? this.trailingDigits,
      numbers: numbers ?? this.numbers,
    );
  }
}
