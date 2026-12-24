import 'package:flutter/material.dart';

import 'data/local_preview_lottery_repository.dart';
import 'data/lottery_result_repository.dart';
import 'screens/lottery_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await LocalPreviewLotteryRepository.create();
  runApp(
    LotteryApp(repository: repository),
  );
}

class LotteryApp extends StatelessWidget {
  const LotteryApp({required this.repository, super.key});

  final LotteryResultRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '宝くじ 当せん番号',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B55)),
        useMaterial3: true,
      ),
      home: LotteryHomePage(repository: repository),
    );
  }
}
