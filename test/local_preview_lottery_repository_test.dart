import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lottery_live_display/data/local_preview_lottery_repository.dart';
import 'package:lottery_live_display/models/lottery_result.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('persists drafts and records, and supports deleting saved records',
      () async {
    final repository = await LocalPreviewLotteryRepository.create();
    addTearDown(repository.dispose);
    expect(repository.isLocalPreview, isTrue);

    final firstResult = LotteryResult.initial().copyWith(
      group: 24,
      numbers: const ['123456'],
    );
    await repository.updateDraft(firstResult);
    await repository.saveCurrentResult();

    final secondResult = firstResult.copyWith(
      groupMode: LotteryGroupMode.none,
      group: 0,
      numbers: const ['654321'],
    );
    await repository.updateDraft(secondResult);
    await repository.saveCurrentResult();

    final reloaded = await LocalPreviewLotteryRepository.create();
    addTearDown(reloaded.dispose);
    final recordsBeforeDelete = (await reloaded.watchState().first).records;
    expect(recordsBeforeDelete, hasLength(2));
    expect(recordsBeforeDelete.first.result.groupMode, LotteryGroupMode.none);

    await reloaded.deleteRecord(recordsBeforeDelete.first.id);
    final remaining = (await reloaded.watchState().first).records;
    expect(remaining, hasLength(1));
    expect(remaining.single.result.group, 24);

    await reloaded.deleteAllRecords();
    expect((await reloaded.watchState().first).records, isEmpty);
    final afterReload = await LocalPreviewLotteryRepository.create();
    addTearDown(afterReload.dispose);
    expect((await afterReload.watchState().first).records, isEmpty);
    expect(
      (await afterReload.watchState().first).draft.groupMode,
      LotteryGroupMode.none,
    );
  });

  test('does not save a result until every number is complete', () async {
    final repository = await LocalPreviewLotteryRepository.create();
    addTearDown(repository.dispose);

    await repository.updateDraft(
      LotteryResult.initial().copyWith(numbers: const ['12']),
    );

    await expectLater(
      repository.saveCurrentResult(),
      throwsA(isA<StateError>()),
    );
    expect((await repository.watchState().first).records, isEmpty);
  });
}
