import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings.dart';
import 'speech.dart';
import 'theme.dart';
import 'screens/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  settings.updateStreak();
  await Speech.init();
  runApp(App(settings: settings));
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class App extends StatelessWidget {
  const App({super.key, required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppSettings>.value(
      value: settings,
      child: ValueListenableBuilder<bool>(
        valueListenable: calmEffects,
        builder: (context, calm, _) => MaterialApp(
          title: 'Складуки',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(calm: calm),
          darkTheme: AppTheme.dark(calm: calm),
          themeMode: settings.themeMode,
          home: const HomeScreen(),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3),
              ),
              child: ScrollConfiguration(
                behavior: const _AppScrollBehavior(),
                child: child!,
              ),
            );
          },
        ),
      ),
    );
  }
}
