import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'map.dart';
import 'achievements_screen.dart';
import 'pairs_screen.dart';
import 'settings.dart';

class ReadingHub extends StatelessWidget {
  const ReadingHub({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final wide = screenSizeOf(context) != ScreenSize.compact;

    final hero = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('📖', style: TextStyle(fontSize: wide ? 120 : 92)),
        const SizedBox(height: 14),
        Text('Вчимося читати!',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900)),
      ],
    );

    final actions = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          height: 72,
          child: TapTile(
            color: AppColors.coral,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen())),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('🗺️', style: TextStyle(fontSize: wide ? 34 : 30)),
                const SizedBox(width: 12),
                Text('Мапа пригод',
                    style: TextStyle(
                        fontSize: wide ? 25 : 21,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 64,
          child: TapTile(
            color: AppColors.grape,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PairsScreen())),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('🧩', style: TextStyle(fontSize: wide ? 30 : 26)),
                const SizedBox(width: 10),
                Text('Знайди пару',
                    style: TextStyle(
                        fontSize: wide ? 22 : 19,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Chip(label: Text('⭐ ${settings.totalStars}')),
            const SizedBox(width: 8),
            Chip(label: Text('📖 ${settings.wordsRead}')),
          ],
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Читання 📖'),
        actions: [
          IconButton(
            tooltip: 'Досягнення',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AchievementsScreen())),
          ),
          IconButton(
            tooltip: 'Для дорослих',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => openSettingsWithGate(context),
          ),
        ],
      ),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 860,
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: Padding(
                  padding: EdgeInsets.all(wide ? 32 : 22),
                  child: c.maxWidth >= 640
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: hero),
                            const SizedBox(width: 28),
                            SizedBox(width: 320, child: actions),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [hero, const SizedBox(height: 22), actions],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
