import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../version.dart';
import '../whatsnew.dart';
import 'parent_stats.dart';
import 'profile_screen.dart';

Future<void> openSettingsWithGate(BuildContext context) async {
  final rnd = Random();
  final a = 3 + rnd.nextInt(6), b = 3 + rnd.nextInt(6);
  final correct = a * b;
  final options = [correct, correct + 2, correct - 3]..shuffle(rnd);

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Тільки для дорослих 🔒'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Скільки буде $a × $b?'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            children: [
              for (final o in options)
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, o == correct),
                  child: Text('$o'),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  if (ok == true && context.mounted) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return Scaffold(
      appBar: AppBar(title: const Text('Налаштування')),
      body: AdaptiveWidth(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('ВЕЛИКІ ЛІТЕРИ'),
              subtitle: const Text('Показувати склади великими літерами'),
              value: s.upperCase,
              onChanged: (v) => s.upperCase = v,
            ),
            ListTile(
              title: const Text('Швидкість мовлення'),
              subtitle: Slider(
                min: 0.2,
                max: 0.7,
                divisions: 10,
                value: s.speechRate,
                label: s.speechRate.toStringAsFixed(2),
                onChanged: (v) => s.speechRate = v,
              ),
            ),
            ListTile(
              title: const Text('Тема'),
              trailing: DropdownButton<ThemeMode>(
                value: s.themeMode,
                onChanged: (m) {
                  if (m != null) s.themeMode = m;
                },
                items: const [
                  DropdownMenuItem(value: ThemeMode.system, child: Text('Системна')),
                  DropdownMenuItem(value: ThemeMode.light, child: Text('Світла')),
                  DropdownMenuItem(value: ThemeMode.dark, child: Text('Темна')),
                ],
              ),
            ),
            ListTile(
              leading: Text(s.activeProfile.emoji, style: const TextStyle(fontSize: 26)),
              title: const Text('Діти'),
              subtitle: Text(s.profileCount > 1
                  ? '${s.profileCount} профілів · зараз грає ${s.activeProfile.name}'
                  : '${s.activeProfile.name} · додай ще одну дитину'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => openProfileSheet(context),
            ),
            ListTile(
              title: const Text('Щоденна мета'),
              subtitle: Text('${s.dailyGoal} слів на день — кільце на головному екрані'),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final goal in dailyGoalOptions)
                    ChoiceChip(
                      label: Text('$goal'),
                      selected: s.dailyGoal == goal,
                      onSelected: (_) => s.dailyGoal = goal,
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.insights_rounded),
              title: const Text('Статистика для батьків'),
              subtitle: Text('⭐ ${s.totalStars} · 📖 ${s.wordsRead} слів · 🔥 ${s.streakDays} дн. поспіль'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const ParentStatsScreen())),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => Speech.say('Привіт! Це перевірка голосу.', rate: s.speechRate),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Перевірити голос'),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: Text('Що нового у v$kAppVersion'),
              subtitle: const Text('Профілі, читалка, набори слів'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showWhatsNew(context),
            ),
            const SizedBox(height: 8),
            const AboutListTile(
              applicationName: 'Складуки',
              applicationVersion: kAppVersion,
              applicationLegalese: 'MIT License · Без реклами та збору даних',
              child: Text('Про застосунок'),
            ),
          ],
        ),
      ),
    );
  }
}
