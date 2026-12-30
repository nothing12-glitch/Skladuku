import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../parent_gate.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../version.dart';
import '../whatsnew.dart';
import 'my_packs_screen.dart';
import 'parent_stats.dart';
import 'profile_screen.dart';

/// Відкриває налаштування лише після батьківської задачки.
Future<void> openSettingsWithGate(BuildContext context) async {
  if (await askParentGate(context) && context.mounted) {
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
            SwitchListTile(
              title: const Text('Спокійний режим'),
              subtitle: const Text('Без різких анімацій, гучних святкувань і звуків'),
              value: s.calmMode,
              onChanged: (v) => s.calmMode = v,
            ),
            ListTile(
              leading: const Icon(Icons.self_improvement_rounded),
              title: const Text('Час до перерви'),
              subtitle: const Text('Скільки хвилин поспіль читати, перш ніж запропонувати відпочинок'),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final limit in restLimitOptions)
                    ChoiceChip(
                      label: Text(limit == 0
                          ? 'вимкнено'
                          : '$limit хв'),
                      selected: s.restLimitMinutes == limit,
                      onSelected: (_) => s.restLimitMinutes = limit,
                    ),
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
              leading: const Icon(Icons.favorite_rounded),
              title: const Text('Мої набори'),
              subtitle: s.customPackCount == 0
                  ? const Text('Додай слова вашої родини — їх бачитиме Повторювач')
                  : Text('${s.customPackCount} наборів, ${s.customWordTotal} слів'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const MyPacksScreen())),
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
              subtitle: const Text('Повторювач, мої набори, хвилинка спокою'),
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
