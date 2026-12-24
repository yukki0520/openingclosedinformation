import 'package:flutter_test/flutter_test.dart';
import 'package:lottery_live_display/models/lottery_result.dart';

void main() {
  group('LotteryResult', () {
    test('accepts 6-digit numbers and groups 01 through 200', () {
      final result = LotteryResult(
        rank: PrizeRank.first,
        group: 200,
        trailingDigits: 6,
        numbers: const ['123456'],
      );

      expect(result.isValid, isTrue);
    });

    test('does not allow 5 trailing digits', () {
      final result = LotteryResult(
        rank: PrizeRank.second,
        group: 1,
        trailingDigits: 5,
        numbers: const ['12345'],
      );

      expect(result.isValid, isFalse);
      expect(LotteryResult.supportedTrailingDigits, isNot(contains(5)));
    });

    test('rejects groups outside 01 through 200 and wrong-length numbers', () {
      final invalidGroup = LotteryResult(
        rank: PrizeRank.first,
        group: 0,
        trailingDigits: 2,
        numbers: const ['12'],
      );
      final invalidNumber = LotteryResult(
        rank: PrizeRank.first,
        group: 1,
        trailingDigits: 2,
        numbers: const ['1x'],
      );

      expect(invalidGroup.isValid, isFalse);
      expect(invalidNumber.isValid, isFalse);
    });

    test('copyWith keeps unmodified prize fields', () {
      final result = LotteryResult(
        rank: PrizeRank.third,
        group: 12,
        trailingDigits: 3,
        numbers: const ['123', '456'],
      );

      final updated = result.copyWith(group: 13);

      expect(updated.rank, PrizeRank.third);
      expect(updated.group, 13);
      expect(updated.trailingDigits, 3);
      expect(updated.numbers, ['123', '456']);
    });
  });
}
