import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../alphabet_data.dart';
import '../data.dart';
import '../math_data.dart';
import '../night_stories_data.dart';
import '../reader_data.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../stories_data.dart';
import '../theme.dart';
import '../version.dart';
import '../whatsnew.dart';
import '../word_packs.dart';
import 'library_screen.dart';
import 'profile_screen.dart';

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
              _ProgressRow(
                  emoji: '📖',
                  label: 'Читалка (тексти прочитано)',
                  done: s.textsRead,
                  total: readerTextCount,
                  color: const Color(0xFF2F9E7E)),
              _ProgressRow(
                  emoji: '🎒',
                  label: 'Набори слів (слів знає)',
                  done: s.wordsKnown,
                  total: packWordCount,
                  color: const Color(0xFFE8843C)),
              _ProgressRow(
                  emoji: '🔁',
                  label: 'Повторювач (слів тримається)',
                  done: s.strongWords,
                  total: packWordCount,
                  color: const Color(0xFF5C7CFA)),
              const SizedBox(height: 18),
              _GroupTitle('Повторення та відпочинок', scheme: scheme),
              _StatWrap(items: [
                _statItem('🔁', ' відповідей у Повторювачі', s.reviewsDone),
                _statItem('✅', 'вірних відповідей', s.reviewsCorrect),
                _statItem('⏳', 'слів у черзі на сьогодні', s.dueReviewCount),
                _statItem('🌳', 'слів на найвищому щаблі', s.matureWords),
                _statItem('👀', 'перемог «Що зникло?»', s.missingWins),
                _statItem('💛', 'своїх наборів', s.customPackCount),
                _statItem('✍️', 'своїх слів', s.customWordTotal),
                _statItem('🌿', 'хвилинок спокою', s.restTaken),
                _statItem('🔥', 'днів із повтореннями', s.reviewDays()),
              ]),
              Text(
                s.restLimitMinutes == 0
                    ? 'Нагадування про перерву вимкнене. Вмикай його, якщо дитина '
                        'читає довго без паузи.'
                    : 'Після ${s.restLimitMinutes} хвилин читання совеня запропонує '
                        'подихати й подивитись у вікно. Дитина може відкласти '
                        'нагадування — ми не блокуємо екран.',
                style: TextStyle(
                    fontSize: 13.5, color: scheme.onSurface.withValues(alpha: 0.75)),
              ),
              if (s.calmMode) ...[
                const SizedBox(height: 8),
                const Text(
                  'Спокійний режим увімкнено: без різких анімацій і святкових звуків.',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ],
              const SizedBox(height: 18),
              _GroupTitle('Діти', scheme: scheme),
              for (final p in s.profiles)
                _ChildRow(
                  emoji: p.emoji,
                  name: p.name,
                  stars: s.starsOf(p.id),
                  streak: s.streakOf(p.id),
                  texts: s.textsReadOf(p.id),
                  active: p.id == s.activeProfileId,
                  onTap: () => openProfileSheet(context),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => openProfileSheet(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(s.profileCount > 1
                      ? 'Керувати профілями'
                      : 'Додати ще одну дитину'),
                ),
              ),
              const SizedBox(height: 18),
              _GroupTitle('Активність за 7 днів', scheme: scheme),
              _WeekChart(days: s.series(7), goal: s.dailyGoal),
              const SizedBox(height: 6),
              Text(
                'За тиждень: ${s.weeklyWords} слів, ${s.weeklyTexts} текстів, '
                '${s.weeklyActiveDays} активних днів'
                '${s.wpmBest > 0 ? ' · найкращий темп ${s.wpmBest.round()} сл./хв' : ''}.',
                style: TextStyle(
                    fontSize: 13.5, color: scheme.onSurface.withValues(alpha: 0.75)),
              ),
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
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _exportProgress(context, s),
                    icon: const Icon(Icons.copy_all_rounded),
                    label: const Text('Копіювати код'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _importProgress(context, s),
                    icon: const Icon(Icons.input_rounded),
                    label: const Text('Відновити з кода'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showWhatsNew(context),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Що нового'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Код — це резервна копія прогресу поточної дитини. Скопіюй його '
                'і встав на іншому пристрої: зірки, казки, набори слів і серійка '
                'повернуться без інтернету й акаунта.',
                style: TextStyle(
                    fontSize: 13, color: scheme.onSurface.withValues(alpha: 0.7)),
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
    if (s.dueReviewCount > 0) {
      out.add(_SuggestionLine(
          emoji: '🔁',
          text: 'У Повторювачі чекає ${s.dueReviewCount} слів. Одне коло — 8 відповідей, '
              'а повторене тримається в голові довше за нове.'));
    }
    if (s.customPackCount == 0) {
      out.add(const _SuggestionLine(
          emoji: '💛',
          text: 'Додайте в «Мої набори» слова вашої родини — імена, улюблені ігри, '
              'домашніх улюбленців. Повторювач навчить і їх.'));
    }
    if (s.textsRead > 6 && s.restLimitMinutes == 0) {
      out.add(const _SuggestionLine(
          emoji: '🌿',
          text: 'У налаштуваннях можна увімкнути хвилинку спокою після кількох '
              'хвилин читання.'));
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

  static Future<void> _exportProgress(BuildContext context, AppSettings s) async {
    final code = s.exportCode();
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Код скопійовано 📋'),
        content: SizedBox(
          height: 170,
          child: SelectableText(
            code,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Готово')),
        ],
      ),
    );
  }

  static Future<void> _importProgress(BuildContext context, AppSettings s) async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Вставити код'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 5,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: const InputDecoration(hintText: 'Код із іншого пристрою'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Скасувати')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Відновити')),
        ],
      ),
    );
    if (code == null || !context.mounted) return;
    final restored = await s.importCode(code);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(restored > 0
          ? 'Повернуто $restored записів прогресу 🦉'
          : 'Код не схожий на складуківський. Спробуй ще раз.'),
    ));
  }

  static Future<void> _confirmReset(BuildContext context, AppSettings s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Скинути прогрес ${s.activeProfile.name}?'),
        content: const Text(
            'Зірки, прочитані слова, вивчені літери, казки, набори та серія днів '
            'обнуляться лишень у цієї дитини. Налаштування теми, голосу й список '
            'дітей залишаться.'),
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

class _ChildRow extends StatelessWidget {
  const _ChildRow({
    required this.emoji,
    required this.name,
    required this.stars,
    required this.streak,
    required this.texts,
    required this.active,
    required this.onTap,
  });

  final String emoji, name;
  final int stars, streak, texts;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? AppColors.teal.withValues(alpha: 0.14)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: active
                ? Border.all(color: AppColors.teal.withValues(alpha: 0.6))
                : null,
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(active ? '$name (зараз грає)' : name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
              ),
              Text('⭐ $stars · 🔥 $streak · 📖 $texts',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface.withValues(alpha: 0.75))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Стовпчики активності за останні 7 днів.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.goal});
  final List<DayActivity> days;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: SizedBox(
        height: 132,
        child: CustomPaint(
          painter: _WeekPainter(
            days: days,
            goal: goal,
            bar: AppColors.grape,
            soft: scheme.onSurface.withValues(alpha: 0.1),
            ink: scheme.onSurface,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _WeekPainter extends CustomPainter {
  const _WeekPainter({
    required this.days,
    required this.goal,
    required this.bar,
    required this.soft,
    required this.ink,
  });

  final List<DayActivity> days;
  final int goal;
  final Color bar, soft, ink;

  static const _labels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

  static int _weekday(String iso) => DateTime.tryParse(iso)?.weekday ?? 1;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final labelBand = 20.0;
    final chart = Rect.fromLTRB(0, 0, size.width, size.height - labelBand);
    final peak = <int>[
      for (final d in days) d.total,
      goal,
    ].reduce((a, b) => a > b ? a : b);
    final maxTotal = peak <= 0 ? 1 : peak;

    final slot = chart.width / days.length;
    final barWidth = (slot * 0.52).clamp(6.0, 34.0);

    final track = Paint()..color = soft;
    final fill = Paint()..color = bar;
    final tp = TextPainter(textDirection: TextDirection.ltr);

    // лінія мети
    if (goal > 0) {
      final y = chart.bottom - chart.height * (goal / maxTotal).clamp(0.0, 1.0);
      final dash = Paint()
        ..color = AppColors.teal.withValues(alpha: 0.75)
        ..strokeWidth = 1.6;
      for (var x = 0.0; x < chart.width; x += 9) {
        canvas.drawLine(Offset(x, y), Offset(x + 5, y), dash);
      }
    }

    for (var i = 0; i < days.length; i++) {
      final total = days[i].total;
      final cx = slot * i + slot / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - barWidth / 2, chart.top + 14, barWidth, chart.height - 14),
          const Radius.circular(7),
        ),
        track,
      );
      final h = chart.height * (total / maxTotal).clamp(0.0, 1.0);
      if (total > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - barWidth / 2, chart.bottom - h, barWidth, h),
            const Radius.circular(7),
          ),
          fill,
        );
        tp.text = TextSpan(
          text: '$total',
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: ink.withValues(alpha: 0.8)),
        );
        tp.layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, chart.bottom - h - tp.height - 2));
      }
      tp.text = TextSpan(
        text: _labels[_weekday(days[i].day) - 1],
        style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: ink.withValues(alpha: 0.6)),
      );
      tp.layout();
      tp.paint(canvas,
          Offset(cx - tp.width / 2, chart.bottom + (labelBand - tp.height) / 2));
    }
  }

  @override
  bool shouldRepaint(_WeekPainter old) =>
      old.goal != goal ||
      old.bar != bar ||
      old.soft != soft ||
      old.ink != ink ||
      old.days.map((d) => '${d.day}:${d.total}').join() !=
          days.map((d) => '${d.day}:${d.total}').join();
}
