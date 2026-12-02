import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings.dart';
import 'theme.dart';
import 'screens/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  settings.updateStreak(); // 🔥 оновлюємо серію днів при кожному запуску
  runApp(App(settings: settings));
}

class App extends StatelessWidget {
  const App({super.key, required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppSettings>.value(
      value: settings,
      child: MaterialApp(
        title: 'Складуки',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: settings.themeMode,
        home: const HomeScreen(),
      ),
    );
  }
}
