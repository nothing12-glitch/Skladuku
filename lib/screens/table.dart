import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';
import '../widgets.dart';

class TableScreen extends StatefulWidget {
  const TableScreen({super.key});
  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  int _playToken = 0; // токен, щоб переривати автопрогравання рядка

  Future<void> _say(String s) =>
      Speech.say(s, rate: context.read<AppSettings>().speechRate);

  Future<void> _playRow(String c) async {
    final token = ++_playToken;
    for (final v in vowels) {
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

    return Scaffold(
      appBar: AppBar(title: const Text('Таблиця складів')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Натисни склад — почуй його. Натисни приголосну зліва — прослухай увесь рядок ▶',
              style: TextStyle(fontSize: 13),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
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
                      for (final v in vowels)
                        cell(v, bg: AppColors.vowelColors[v], fg: AppColors.ink),
                    ]),
                    for (final c in consonants)
                      Row(children: [
                        cell(c, onTap: () => _playRow(c)),
                        for (final v in vowels)
                          cell('$c$v',
                              bg: AppColors.vowelColors[v]!.withValues(alpha: 0.18)),
                      ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
