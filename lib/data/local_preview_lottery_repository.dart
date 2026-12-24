import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/lottery_result.dart';
import '../models/saved_lottery_record.dart';
import 'lottery_result_repository.dart';

class LocalPreviewLotteryRepository implements LotteryResultRepository {
  LocalPreviewLotteryRepository._({
    required SharedPreferences preferences,
    required LotteryResult draft,
    required List<SavedLotteryRecord> records,
  })  : _preferences = preferences,
        _draft = draft,
        _records = records;

  static const _draftKey = 'lottery.preview.draft.v1';
  static const _recordsKey = 'lottery.preview.records.v1';

  final SharedPreferences _preferences;
  final StreamController<LotteryRepositoryState> _updates =
      StreamController<LotteryRepositoryState>.broadcast();
  Future<void> _writeTail = Future<void>.value();
  LotteryResult _draft;
  List<SavedLotteryRecord> _records;

  static Future<LocalPreviewLotteryRepository> create() async {
    final preferences = await SharedPreferences.getInstance();
    final draftJson = preferences.getString(_draftKey);
    final recordsJson = preferences.getString(_recordsKey);
    return LocalPreviewLotteryRepository._(
      preferences: preferences,
      draft: draftJson == null
          ? LotteryResult.initial()
          : _decodeResult(draftJson),
      records: recordsJson == null ? [] : _decodeRecords(recordsJson),
    );
  }

  @override
  bool get isLocalPreview => true;

  @override
  Stream<LotteryRepositoryState> watchState() {
    return Stream<LotteryRepositoryState>.multi((controller) {
      controller.add(_state);
      final subscription = _updates.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<void> updateDraft(LotteryResult result) async {
    if (!result.isValid) throw ArgumentError.value(result, 'result');
    _draft = result;
    _updates.add(_state);
    await _writePreference(_draftKey, jsonEncode(result.toJson()));
  }

  @override
  Future<void> saveCurrentResult() async {
    if (!_draft.isComplete) {
      throw StateError('Enter every winning number before saving.');
    }
    final record = SavedLotteryRecord(
      id: _newRecordId(),
      savedAt: DateTime.now().toUtc(),
      result: _draft,
    );
    final nextRecords = [record, ..._records];
    await _writePreference(_recordsKey, _encodeRecords(nextRecords));
    _records = nextRecords;
    _updates.add(_state);
  }

  @override
  Future<void> deleteRecord(String id) async {
    final nextRecords = _records.where((record) => record.id != id).toList();
    if (nextRecords.length == _records.length) return;
    await _writePreference(_recordsKey, _encodeRecords(nextRecords));
    _records = nextRecords;
    _updates.add(_state);
  }

  @override
  Future<void> deleteAllRecords() async {
    if (_records.isEmpty) return;
    await _writePreference(_recordsKey, '[]');
    _records = [];
    _updates.add(_state);
  }

  LotteryRepositoryState get _state =>
      LotteryRepositoryState(draft: _draft, records: _records);

  Future<void> _writePreference(String key, String value) {
    final completion = Completer<void>();
    _writeTail = _writeTail.then((_) async {
      try {
        if (!await _preferences.setString(key, value)) {
          throw StateError('Could not save local lottery data.');
        }
        completion.complete();
      } catch (error, stackTrace) {
        completion.completeError(error, stackTrace);
      }
    });
    return completion.future;
  }

  String _newRecordId() {
    var id = DateTime.now().toUtc().microsecondsSinceEpoch.toString();
    var suffix = 0;
    while (_records.any((record) => record.id == id)) {
      suffix++;
      id = '${DateTime.now().toUtc().microsecondsSinceEpoch}-$suffix';
    }
    return id;
  }

  static LotteryResult _decodeResult(String json) {
    final value = jsonDecode(json);
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved lottery draft');
    }
    return LotteryResult.fromJson(value);
  }

  static List<SavedLotteryRecord> _decodeRecords(String json) {
    final value = jsonDecode(json);
    if (value is! List ||
        value.any((record) => record is! Map<String, dynamic>)) {
      throw const FormatException('Invalid saved lottery records');
    }
    return value
        .cast<Map<String, dynamic>>()
        .map(SavedLotteryRecord.fromJson)
        .toList();
  }

  static String _encodeRecords(List<SavedLotteryRecord> records) {
    return jsonEncode(records.map((record) => record.toJson()).toList());
  }

  Future<void> dispose() => _updates.close();
}
