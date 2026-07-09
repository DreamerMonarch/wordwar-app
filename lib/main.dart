import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/word_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await WordRepository.instance.initialize();

  runApp(const WordWarApp());
}

class WordWarApp extends StatelessWidget {
  const WordWarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordWar',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.darkTheme,

      home: const HomeScreen(),
    );
  }
}