import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lottery_result_repository.dart';
import '../models/lottery_result.dart';

class LotteryHomePage extends StatefulWidget {
  const LotteryHomePage({required this.repository, super.key});

  final LotteryResultRepository repository;

  @override
  State<LotteryHomePage> createState() => _LotteryHomePageState();
}

class _LotteryHomePageState extends State<LotteryHomePage> {
  late Stream<LotteryResult> _resultStream;
  bool? _displayMode;

  @override
  void initState() {
    super.initState();
    _resultStream = widget.repository.watchResult();
  }

  @override
  void didUpdateWidget(covariant LotteryHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _resultStream = widget.repository.watchResult();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _displayMode ??= MediaQuery.sizeOf(context).width >= 700;
  }

  @override
  Widget build(BuildContext context) {
    final displayMode = _displayMode ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('宝くじ 当せん番号'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _displayMode = !displayMode),
            icon: Icon(displayMode ? Icons.edit_outlined : Icons.tv_outlined),
            label: Text(displayMode ? '編集' : '表示'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<LotteryResult>(
        stream: _resultStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('当せん番号を読み込めませんでした: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final result = snapshot.data!;
          return Column(
            children: [
              _SyncNotice(isLocalPreview: widget.repository.isLocalPreview),
              Expanded(
                child: displayMode
                    ? _LotteryDisplay(result: result)
                    : _LotteryEditor(
                        result: result,
                        onChanged: _saveResult,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _saveResult(LotteryResult result) async {
    try {
      await widget.repository.saveResult(result);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存できませんでした: $error')),
      );
    }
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
              'ローカルプレビューです。この端末内だけで更新され、'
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
  });

  final LotteryResult result;
  final ValueChanged<LotteryResult> onChanged;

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
        DropdownButtonFormField<int>(
          value: result.group,
          decoration: const InputDecoration(labelText: '組'),
          items: List.generate(200, (index) => index + 1)
              .map((group) => DropdownMenuItem(
                    value: group,
                    child: Text('${group.toString().padLeft(2, '0')}組'),
                  ))
              .toList(),
          onChanged: (group) {
            if (group != null) onChanged(result.copyWith(group: group));
          },
        ),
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
      ],
    );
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
                  '${result.group.toString().padLeft(2, '0')}組  ${result.rank.label}',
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
