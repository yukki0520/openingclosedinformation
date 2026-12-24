import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lottery_live_display/data/local_preview_lottery_repository.dart';
import 'package:lottery_live_display/models/lottery_result.dart';
import 'package:lottery_live_display/screens/lottery_home_page.dart';

void main() {
  testWidgets('shows saved records and removes a selected record',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = await LocalPreviewLotteryRepository.create();
    addTearDown(repository.dispose);
    await repository.updateDraft(
      LotteryResult.initial().copyWith(numbers: const ['123456']),
    );
    await repository.saveCurrentResult();

    await tester.pumpWidget(
      MaterialApp(home: LotteryHomePage(repository: repository)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('保存履歴'));
    await tester.pumpAndSettle();

    expect(find.textContaining('123456  /  下6桁'), findsOneWidget);
    await tester.tap(find.byTooltip('この記録を削除'));
    await tester.pumpAndSettle();
    expect(find.text('保存した記録はありません'), findsOneWidget);
  });
}
