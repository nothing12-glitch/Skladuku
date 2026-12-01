import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings.dart';
import 'speech.dart';
import 'theme.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  await Speech.init();
  runApp(ChangeNotifierProvider.value(value: settings, child: const SkladykyApp()));
}

class SkladykyApp extends StatelessWidget {
  const SkladykyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return MaterialApp(
      title: 'Складики',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      home: const HomeScreen(),
    );
  }
}
