import 'lottery_result.dart';

class SavedLotteryRecord {
  const SavedLotteryRecord({
    required this.id,
    required this.savedAt,
    required this.result,
  });

  final String id;
  final DateTime savedAt;
  final LotteryResult result;

  Map<String, Object?> toJson() => {
        'id': id,
        'savedAt': savedAt.toIso8601String(),
        'result': result.toJson(),
      };

  factory SavedLotteryRecord.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final savedAt = json['savedAt'];
    final result = json['result'];
    if (id is! String ||
        savedAt is! String ||
        result is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved lottery record');
    }
    return SavedLotteryRecord(
      id: id,
      savedAt: DateTime.parse(savedAt),
      result: LotteryResult.fromJson(result),
    );
  }
}
