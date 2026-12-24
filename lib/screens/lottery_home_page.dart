import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lottery_result_repository.dart';
import '../models/lottery_result.dart';
import '../models/saved_lottery_record.dart';

enum _PageMode { editor, display, history }

class LotteryHomePage extends StatefulWidget {
  const LotteryHomePage({required this.repository, super.key});

  final LotteryResultRepository repository;

  @override
  State<LotteryHomePage> createState() => _LotteryHomePageState();
}

class _LotteryHomePageState extends State<LotteryHomePage> {
  late Stream<LotteryRepositoryState> _stateStream;
  _PageMode? _pageMode;

  @override
  void initState() {
    super.initState();
    _stateStream = widget.repository.watchState();
  }

  @override
  void didUpdateWidget(covariant LotteryHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _stateStream = widget.repository.watchState();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pageMode ??= MediaQuery.sizeOf(context).width >= 700
        ? _PageMode.display
        : _PageMode.editor;
  }

  @override
  Widget build(BuildContext context) {
    final pageMode = _pageMode ?? _PageMode.editor;
    return Scaffold(
      appBar: AppBar(
        title: const Text('宝くじ 当せん番号'),
        actions: [
          if (pageMode == _PageMode.history)
            TextButton.icon(
              onPressed: () => setState(() => _pageMode = _PageMode.editor),
              icon: const Icon(Icons.arrow_back),
              label: const Text('戻る'),
            )
          else
            TextButton.icon(
              onPressed: () => setState(
                () => _pageMode = pageMode == _PageMode.display
                    ? _PageMode.editor
                    : _PageMode.display,
              ),
              icon: Icon(
                pageMode == _PageMode.display
                    ? Icons.edit_outlined
                    : Icons.tv_outlined,
              ),
              label: Text(pageMode == _PageMode.display ? '編集' : '表示'),
            ),
          IconButton(
            tooltip: '保存履歴',
            onPressed: () => setState(() => _pageMode = _PageMode.history),
            icon: const Icon(Icons.history),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<LotteryRepositoryState>(
        stream: _stateStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('保存データを読み込めませんでした: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final state = snapshot.data!;
          return Column(
            children: [
              _SyncNotice(isLocalPreview: widget.repository.isLocalPreview),
              Expanded(
                child: switch (pageMode) {
                  _PageMode.editor => _LotteryEditor(
                      result: state.draft,
                      onChanged: _updateDraft,
                      onSave: _saveCurrentResult,
                    ),
                  _PageMode.display => _LotteryDisplay(result: state.draft),
                  _PageMode.history => _LotteryHistory(
                      records: state.records,
                      onDelete: _deleteRecord,
                      onDeleteAll: _deleteAllRecords,
                    ),
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _updateDraft(LotteryResult result) async {
    try {
      await widget.repository.updateDraft(result);
    } catch (error) {
      _showError('下書きを保存できませんでした: $error');
    }
  }

  Future<void> _saveCurrentResult() async {
    try {
      await widget.repository.saveCurrentResult();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('記録を保存しました')),
      );
    } catch (error) {
      _showError('記録を保存できませんでした: $error');
    }
  }

  Future<void> _deleteRecord(SavedLotteryRecord record) async {
    try {
      await widget.repository.deleteRecord(record.id);
    } catch (error) {
      _showError('記録を削除できませんでした: $error');
    }
  }

  Future<void> _deleteAllRecords() async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('保存履歴をすべて削除しますか？'),
            content: const Text('削除した記録は元に戻せません。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('すべて削除'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    try {
      await widget.repository.deleteAllRecords();
    } catch (error) {
      _showError('保存履歴を削除できませんでした: $error');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _SyncNotice extends StatelessWidget {
  const _SyncNotice({required this.isLocalPreview});

  final bool isLocalPreview;

  @override
  Widget build(BuildContext context) {
    if (!isLocalPreview) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: colors.onSecondaryContainer),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'このブラウザに下書きと保存履歴を保存します。'
              'iPhone・iPad間の同期にはバックエンド設定が必要です。',
            ),
          ),
        ],
      ),
    );
  }
}

class _LotteryEditor extends StatelessWidget {
  const _LotteryEditor({
    required this.result,
    required this.onChanged,
    required this.onSave,
  });

  final LotteryResult result;
  final ValueChanged<LotteryResult> onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('当せん番号を編集', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 20),
        DropdownButtonFormField<PrizeRank>(
          value: result.rank,
          decoration: const InputDecoration(labelText: '等級'),
          items: PrizeRank.values
              .map((rank) => DropdownMenuItem(
                    value: rank,
                    child: Text(rank.label),
                  ))
              .toList(),
          onChanged: (rank) {
            if (rank != null) onChanged(result.copyWith(rank: rank));
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          value: result.numbers.length,
          decoration: const InputDecoration(labelText: '番号の数'),
          items: List.generate(
            LotteryResult.maxNumberCount,
            (index) => index + 1,
          )
              .map((count) => DropdownMenuItem(
                    value: count,
                    child: Text('$count個'),
                  ))
              .toList(),
          onChanged: (count) {
            if (count == null) return;
            final numbers = List<String>.of(result.numbers);
            if (numbers.length < count) {
              numbers.addAll(List.filled(count - numbers.length, ''));
            } else {
              numbers.removeRange(count, numbers.length);
            }
            onChanged(result.copyWith(numbers: numbers));
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          value: result.trailingDigits,
          decoration: const InputDecoration(labelText: '番号の下何桁'),
          items: LotteryResult.supportedTrailingDigits
              .map((digits) => DropdownMenuItem(
                    value: digits,
                    child: Text('$digits桁'),
                  ))
              .toList(),
          onChanged: (digits) {
            if (digits == null) return;
            onChanged(
              result.copyWith(
                trailingDigits: digits,
                numbers: List.filled(result.numbers.length, ''),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<LotteryGroupMode>(
          value: result.groupMode,
          decoration: const InputDecoration(labelText: '組の指定方法'),
          items: LotteryGroupMode.values
              .map((mode) => DropdownMenuItem(
                    value: mode,
                    child: Text(mode.label),
                  ))
              .toList(),
          onChanged: (mode) {
            if (mode == null) return;
            onChanged(
              result.copyWith(
                groupMode: mode,
                group: _groupValueForMode(result, mode),
              ),
            );
          },
        ),
        if (result.groupMode != LotteryGroupMode.none) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: result.group,
            decoration: InputDecoration(
              labelText: result.groupMode == LotteryGroupMode.number
                  ? '組 (宝くじの組番号)'
                  : '組の下一桁',
            ),
            items: _groupOptions(result.groupMode)
                .map((group) => DropdownMenuItem(
                      value: group,
                      child: Text(
                        result.groupMode == LotteryGroupMode.number
                            ? '${group.toString().padLeft(2, '0')}組'
                            : '$group',
                      ),
                    ))
                .toList(),
            onChanged: (group) {
              if (group != null) onChanged(result.copyWith(group: group));
            },
          ),
        ],
        const SizedBox(height: 24),
        Text('当せん番号', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (var index = 0; index < result.numbers.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextFormField(
              key: ValueKey('number-$index-${result.trailingDigits}'),
              initialValue: result.numbers[index],
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: result.trailingDigits,
              decoration: InputDecoration(
                labelText: '番号 ${index + 1}',
                hintText: List.filled(result.trailingDigits, '0').join(),
                suffixText: '下${result.trailingDigits}桁',
                counterText: '',
              ),
              onChanged: (number) {
                final numbers = List<String>.of(result.numbers);
                numbers[index] = number;
                onChanged(result.copyWith(numbers: numbers));
              },
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: result.isComplete ? onSave : null,
          icon: const Icon(Icons.save_outlined),
          label: const Text('この結果を保存'),
        ),
      ],
    );
  }

  static List<int> _groupOptions(LotteryGroupMode mode) {
    return switch (mode) {
      LotteryGroupMode.number => List.generate(200, (index) => index + 1),
      LotteryGroupMode.lastDigit => List.generate(10, (index) => index),
      LotteryGroupMode.none => const [],
    };
  }

  static int _groupValueForMode(
    LotteryResult result,
    LotteryGroupMode newMode,
  ) {
    return switch (newMode) {
      LotteryGroupMode.number => switch (result.groupMode) {
          LotteryGroupMode.number => result.group,
          LotteryGroupMode.lastDigit =>
            result.group == 0 ? 10 : result.group,
          LotteryGroupMode.none => 1,
        },
      LotteryGroupMode.lastDigit => switch (result.groupMode) {
          LotteryGroupMode.number => result.group % 10,
          LotteryGroupMode.lastDigit => result.group,
          LotteryGroupMode.none => 0,
        },
      LotteryGroupMode.none => 0,
    };
  }
}

class _LotteryDisplay extends StatelessWidget {
  const _LotteryDisplay({required this.result});

  final LotteryResult result;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${result.groupLabel}  ${result.rank.label}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: result.numbers.map((number) {
                    return Chip(
                      label: Text(
                        number.isEmpty ? '未入力' : number,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text('下${result.trailingDigits}桁'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LotteryHistory extends StatelessWidget {
  const _LotteryHistory({
    required this.records,
    required this.onDelete,
    required this.onDeleteAll,
  });

  final List<SavedLotteryRecord> records;
  final ValueChanged<SavedLotteryRecord> onDelete;
  final VoidCallback onDeleteAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '保存履歴 (${records.length})',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              if (records.isNotEmpty)
                TextButton.icon(
                  onPressed: onDeleteAll,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('すべて削除'),
                ),
            ],
          ),
        ),
        Expanded(
          child: records.isEmpty
              ? const Center(child: Text('保存した記録はありません'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: records.length,
                  itemBuilder: (context, index) => _SavedRecordTile(
                    record: records[index],
                    onDelete: () => onDelete(records[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SavedRecordTile extends StatelessWidget {
  const _SavedRecordTile({
    required this.record,
    required this.onDelete,
  });

  final SavedLotteryRecord record;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${record.result.groupLabel}  ${record.result.rank.label}'),
        subtitle: Text(
          '${record.result.numbers.join(' ・ ')}'
          '  /  下${record.result.trailingDigits}桁'
          '\n${_formatDate(record.savedAt)}',
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'この記録を削除',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }

  static String _formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${local.year}/${twoDigits(local.month)}/${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}
