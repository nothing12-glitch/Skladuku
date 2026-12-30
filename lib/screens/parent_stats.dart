import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../alphabet_data.dart';
import '../data.dart';
import '../math_data.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../stories_data.dart';
import '../theme.dart';
import '../version.dart';
import 'library_screen.dart';
import 'night_stories_screen.dart';

class ParentStatsScreen extends StatelessWidget {
  const ParentStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final unlocked = achievements.where((a) => a.check(s)).length;
    final scheme = Theme.of(context).colorScheme;

    final suggestions = _suggestions(s);

    return Scaffold(
      appBar: AppBar(title: const Text('Для батьків 👨‍👩‍👧')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _OverviewCard(
                streakDays: s.streakDays,
                streakBonus: s.streakBonus,
                stars: s.totalStars,
                starsMax: s.locationStarsMax,
                achievementsUnlocked: unlocked,
                achievementsTotal: achievements.length,
                lastPlayed: s.lastPlayDate,
              ),
              const SizedBox(height: 18),
              _GroupTitle('Прогрес за розділами', scheme: scheme),
              _ProgressRow(
                  emoji: '📖',
                  label: 'Читання (рівні мапи)',
                  done: s.levelsDone,
                  total: s.totalLevels,
                  color: AppColors.coral),
              _ProgressRow(
                  emoji: '🔤',
                  label: 'Азбука (літери)',
                  done: s.lettersLearned,
                  total: ukrainianAlphabet.length,
                  color: AppColors.teal),
              _ProgressRow(
                  emoji: '🔢',
                  label: 'Лічба (цифри)',
                  done: s.numbersLearned,
                  total: mathNumbers.length,
                  color: AppColors.grape),
              _ProgressRow(
                  emoji: '📚',
                  label: 'Казки та нічні історії',
                  done: s.storiesRead,
                  total: stories.length + nightTales.length,
                  color: AppColors.sky),
              _ProgressRow(
                  emoji: '🗃️',
                  label: 'Бібліотека (розділи відкрито)',
                  done: s.librarySectionsVisited,
                  total: librarySectionCount,
                  color: const Color(0xFFFFA94D)),
              const SizedBox(height: 18),
              _GroupTitle('Локації мапи пригод', scheme: scheme),
              for (final loc in locations)
                _ProgressRow(
                    emoji: loc.emoji,
                    label: loc.name,
                    done: s.locationStars(loc),
                    total: loc.levels.length * 3,
                    color: _locColor(loc.id)),
              const SizedBox(height: 18),
              _GroupTitle('Активність', scheme: scheme),
              _StatWrap(items: [
                _statItem('🔊', 'складів прослухано', s.syllablesHeard),
                _statItem('👄', 'слів прочитано', s.wordsRead),
                _statItem('🎮', 'раундів «Збери слово»', s.gamesPlayed),
                _statItem('💯', 'без помилок', s.perfectRounds),
                _statItem('🃏', 'перемог у Меморі', s.memoryWins),
                _statItem('🎯', 'ігор «Порахуй»', s.countingWins),
                _statItem('➕', 'розв\'язаних прикладів', s.additionWins),
              ]),
              const SizedBox(height: 18),
              _GroupTitle('Що варто повторити', scheme: scheme),
              if (suggestions.isEmpty)
                const _SuggestionLine(emoji: '🎉', text: 'Усі розділи пройдені. '
                    'Можна складати власні слова з таблички складів.')
              else
                for (final line in suggestions) line,
              const SizedBox(height: 18),
              _GroupTitle('Як зберігаються дані', scheme: scheme),
              Text(
                'Увесь прогрес живе лише на цьому пристрої. Застосунок не має '
                'інтернету, не просить акаунт, не показує рекламу і нікуди не '
                'надсилає звіти про дитину. Видалити його можна кнопкою нижче.',
                style: TextStyle(fontSize: 14, color: scheme.onSurface.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 22),
              FilledButton.tonalIcon(
                onPressed: () => _confirmReset(context, s),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Скинути весь прогрес'),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text('Складуки v$kAppVersion · ${Speech.platformName}',
                    style: TextStyle(
                        fontSize: 12, color: scheme.onSurface.withValues(alpha: 0.5))),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  static List<Widget> _suggestions(AppSettings s) {
    final out = <Widget>[];
    if (s.lettersToPractice.isNotEmpty) {
      out.add(_SuggestionLine(
          emoji: '🔤',
          text: 'В Азбуці ще не відкрито ${s.lettersToPractice.length} літер: '
              '${s.lettersToPractice.take(6).join(', ')}'
              '${s.lettersToPractice.length > 6 ? '…' : ''}'));
    }
    if (s.numbersToPractice.isNotEmpty) {
      out.add(_SuggestionLine(
          emoji: '🔢',
          text: 'У Лічбі залишилося ${s.numbersToPractice.length} цифр: '
              '${s.numbersToPractice.join(', ')}'));
    }
    if (s.locationsToPractice.isNotEmpty) {
      out.add(_SuggestionLine(
          emoji: '🗺️',
          text: 'Мапа пригод: ще не почато тут — '
              '${s.locationsToPractice.map((l) => '${l.emoji} ${l.name}').join(', ')}'));
    }
    if (s.streakDays < 3) {
      out.add(const _SuggestionLine(
          emoji: '🔥',
          text: 'Заходьте 3 дні поспіль — тоді зірки рахуватимуться з бонусом ×2.'));
    }
    if (s.syllablesHeard < 20) {
      out.add(const _SuggestionLine(
          emoji: '🧩',
          text: 'Почніть із Таблиці складів: тап на приголосну озвучує весь рядок.'));
    }
    return out;
  }

  static Color _locColor(int id) => const [
        AppColors.teal,
        AppColors.sky,
        AppColors.grape,
        AppColors.coral,
        Color(0xFFFFD43B),
        Color(0xFF20C997),
      ][(id - 1) % 6];

  static MapEntry<String, String> _statItem(String emoji, String label, int value) =>
      MapEntry('$emoji $value', label);

  static Future<void> _confirmReset(BuildContext context, AppSettings s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Скинути прогрес?'),
        content: const Text(
            'Зірки, прочитані слова, вивчені літери, казки та серія днів обнуляться. '
            'Налаштування теми й голосу залишаться.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Скасувати')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Скинути')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await s.resetAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Прогрес скинуто. Гарних нових читань! 🦉')),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.streakDays,
    required this.streakBonus,
    required this.stars,
    required this.starsMax,
    required this.achievementsUnlocked,
    required this.achievementsTotal,
    required this.lastPlayed,
  });

  final int streakDays, streakBonus, stars, starsMax, achievementsUnlocked, achievementsTotal;
  final DateTime lastPlayed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = starsMax == 0 ? 0 : (stars * 100 / starsMax).round();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.coral.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.coral.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🦉', style: TextStyle(fontSize: 40)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$stars з $starsMax зірок',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    Text('Це $shown% усього змісту застосунку',
                        style: TextStyle(
                            fontSize: 13, color: scheme.onSurface.withValues(alpha: 0.75))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill('🔥 $streakDays дн. поспіль'
                  '${streakBonus > 0 ? ' · бонус ×${streakBonus + 1}' : ''}'),
              _Pill('🏅 $achievementsUnlocked / $achievementsTotal відзнак'),
              _Pill('📅 ${_date(lastPlayed)}'),
            ],
          ),
        ],
      ),
    );
  }

  static String _date(DateTime d) => '${d.day.toString().padLeft(2, '0')}.'
      '${d.month.toString().padLeft(2, '0')}.${d.year}';
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text, {required this.scheme});
  final String text;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text.toUpperCase(),
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                color: scheme.onSurface.withValues(alpha: 0.6))),
      );
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.emoji,
    required this.label,
    required this.done,
    required this.total,
    required this.color,
  });

  final String emoji, label;
  final int done, total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ),
              Text('$done / $total',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: done >= total ? AppColors.teal : scheme.onSurface)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 9,
              backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(
                  done >= total ? AppColors.teal : color),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatWrap extends StatelessWidget {
  const _StatWrap({required this.items});
  final List<MapEntry<String, String>> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final it in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(it.key,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                Text(it.value,
                    style: TextStyle(
                        fontSize: 11.5, color: scheme.onSurface.withValues(alpha: 0.65))),
              ],
            ),
          ),
      ],
    );
  }
}

class _SuggestionLine extends StatelessWidget {
  const _SuggestionLine({required this.emoji, required this.text});
  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14.5, height: 1.35)),
          ),
        ],
      ),
    );
  }
}
