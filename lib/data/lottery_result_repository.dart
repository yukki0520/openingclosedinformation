import '../models/lottery_result.dart';
import '../models/saved_lottery_record.dart';

abstract interface class LotteryResultRepository {
  bool get isLocalPreview;

  Stream<LotteryRepositoryState> watchState();

  Future<void> updateDraft(LotteryResult result);

  Future<void> saveCurrentResult();

  Future<void> deleteRecord(String id);

  Future<void> deleteAllRecords();
}

class LotteryRepositoryState {
  LotteryRepositoryState({
    required this.draft,
    required List<SavedLotteryRecord> records,
  }) : records = List.unmodifiable(records);

  final LotteryResult draft;
  final List<SavedLotteryRecord> records;
}
