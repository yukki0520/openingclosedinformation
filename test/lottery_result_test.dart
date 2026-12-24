import 'package:flutter_test/flutter_test.dart';
import 'package:lottery_live_display/models/lottery_result.dart';

void main() {
  group('LotteryResult', () {
    test('accepts 6-digit numbers and groups 01 through 200', () {
      final result = LotteryResult(
        rank: PrizeRank.first,
        groupMode: LotteryGroupMode.number,
        group: 200,
        trailingDigits: 6,
        numbers: const ['123456'],
      );

      expect(result.isValid, isTrue);
    });

    test('does not allow 5 trailing digits', () {
      final result = LotteryResult(
        rank: PrizeRank.second,
        groupMode: LotteryGroupMode.number,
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
        groupMode: LotteryGroupMode.number,
        group: 0,
        trailingDigits: 2,
        numbers: const ['12'],
      );
      final invalidNumber = LotteryResult(
        rank: PrizeRank.first,
        groupMode: LotteryGroupMode.number,
        group: 1,
        trailingDigits: 2,
        numbers: const ['1x'],
      );

      expect(invalidGroup.isValid, isFalse);
      expect(invalidNumber.isValid, isFalse);
    });

    test('supports a group suffix or no group', () {
      final suffix = LotteryResult.initial().copyWith(
        groupMode: LotteryGroupMode.lastDigit,
        group: 0,
      );
      final noGroup = LotteryResult.initial().copyWith(
        groupMode: LotteryGroupMode.none,
        group: 0,
      );

      expect(suffix.isValid, isTrue);
      expect(suffix.groupLabel, '組の下一桁: 0');
      expect(noGroup.isValid, isTrue);
      expect(noGroup.groupLabel, '組なし');
    });

    test('allows incomplete number drafts but does not allow saving them', () {
      final result = LotteryResult.initial().copyWith(
        numbers: const ['12'],
      );

      expect(result.isValid, isTrue);
      expect(result.isComplete, isFalse);
    });

    test('copyWith keeps unmodified prize fields', () {
      final result = LotteryResult(
        rank: PrizeRank.third,
        groupMode: LotteryGroupMode.number,
        group: 12,
        trailingDigits: 3,
        numbers: const ['123', '456'],
      );

      final updated = result.copyWith(group: 13);

      expect(updated.rank, PrizeRank.third);
      expect(updated.group, 13);
      expect(updated.trailingDigits, 3);
      expect(updated.numbers, ['123', '456']);
      expect(updated.groupMode, LotteryGroupMode.number);
    });

    test('round trips group mode and number values through JSON', () {
      final result = LotteryResult.initial().copyWith(
        groupMode: LotteryGroupMode.lastDigit,
        group: 7,
      );

      final decoded = LotteryResult.fromJson(result.toJson());

      expect(decoded.groupMode, LotteryGroupMode.lastDigit);
      expect(decoded.group, 7);
      expect(decoded.trailingDigits, 6);
    });
  });
}
