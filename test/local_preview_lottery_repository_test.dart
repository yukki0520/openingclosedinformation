import 'package:flutter_test/flutter_test.dart';
import 'package:lottery_live_display/data/local_preview_lottery_repository.dart';
import 'package:lottery_live_display/models/lottery_result.dart';

void main() {
  test('publishes local edits and identifies itself as a preview', () async {
    final repository = LocalPreviewLotteryRepository();
    addTearDown(repository.dispose);
    final firstResult = repository.watchResult().first;

    final updatedResult = LotteryResult.initial().copyWith(group: 24);
    await repository.saveResult(updatedResult);

    expect(repository.isLocalPreview, isTrue);
    expect((await firstResult).group, 1);
    expect((await repository.watchResult().first).group, 24);
  });
}
