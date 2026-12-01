import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';
import '../widgets.dart';

class TableScreen extends StatefulWidget {
  const TableScreen({super.key, this.levelId});
  final int? levelId;
  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  int _playToken = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = widget.levelId;
      if (id != null && mounted) {
        final s = context.read<AppSettings>();
        if (s.getLevelStars(id) < 1) s.setLevelStars(id, 1);
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _say(String s) =>
      Speech.say(s, rate: context.read<AppSettings>().speechRate);

  Future<void> _playRow(String c, List<String> cols) async {
    final token = ++_playToken;
    for (final v in cols) {
      if (!mounted || token != _playToken) return;
      await _say('$c$v');
    }
  }

  void _tap(String s) {
    _playToken++;
    _say(s);
  }

  @override
  Widget build(BuildContext context) {
    final upper = context.watch<AppSettings>().upperCase;
    final scheme = Theme.of(context).colorScheme;
    String show(String s) => upper ? s.toUpperCase() : s;

    Widget cell(String text, {Color? bg, Color? fg, VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.all(4),
          child: SizedBox(
            width: 68,
            height: 62,
            child: TapTile(
              color: bg,
              onTap: onTap ?? () => _tap(text),
              child: Text(show(text),
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900, color: fg ?? scheme.onSurface)),
            ),
          ),
        );

    Widget grid(List<String> rows, List<String> cols) => SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const SizedBox(
                    width: 76,
                    height: 70,
                    child: Center(
                      child: Text('▶\nрядок',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  for (final v in cols)
                    cell(v, bg: AppColors.vowelColors[vowelSound[v]], fg: AppColors.ink),
                ]),
                for (final c in rows)
                  Row(children: [
                    cell(c, onTap: () => _playRow(c, cols)),
                    for (final v in cols)
                      cell('$c$v',
                          bg: AppColors.vowelColors[vowelSound[v]]!.withValues(alpha: 0.18)),
                  ]),
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Таблиця складів'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Тверді'),
            Tab(text: "М'які"),
            Tab(text: 'Апостроф'),
          ],
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Натисни склад — почуй його. Натисни приголосну зліва — прослухай рядок ▶',
              style: TextStyle(fontSize: 13),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                grid(consonants, vowels),
                grid(softConsonants, softVowels),
                grid(apoConsonants, apoVowels),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
