import '../models/lottery_result.dart';

abstract interface class LotteryResultRepository {
  bool get isLocalPreview;

  Stream<LotteryResult> watchResult();

  Future<void> saveResult(LotteryResult result);
}
