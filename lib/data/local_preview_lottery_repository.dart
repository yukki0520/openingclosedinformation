import 'dart:async';

import '../models/lottery_result.dart';
import 'lottery_result_repository.dart';

class LocalPreviewLotteryRepository implements LotteryResultRepository {
  LocalPreviewLotteryRepository({LotteryResult? initialResult})
      : _currentResult = initialResult ?? LotteryResult.initial();

  LotteryResult _currentResult;
  final StreamController<LotteryResult> _updates =
      StreamController<LotteryResult>.broadcast();

  @override
  bool get isLocalPreview => true;

  @override
  Stream<LotteryResult> watchResult() {
    return Stream<LotteryResult>.multi((controller) {
      controller.add(_currentResult);
      final subscription = _updates.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<void> saveResult(LotteryResult result) async {
    _currentResult = result;
    _updates.add(result);
  }

  Future<void> dispose() => _updates.close();
}
