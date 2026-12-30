import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';
import '../whatsnew.dart';
import '../widgets.dart';
import 'alphabet_screen.dart';
import 'achievements_screen.dart';
import 'library_screen.dart';
import 'my_packs_screen.dart';
import 'math_screen.dart';
import 'profile_screen.dart';
import 'reader_screen.dart';
import 'reading_hub.dart';
import 'rest_screen.dart';
import 'review_screen.dart';
import 'settings.dart';
import 'stories_screen.dart';
import 'voice_screen.dart';
import 'word_packs_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _restTicker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _openShortcut();
      maybeShowWhatsNew(context);
    });
    // Раз на хвилину перевіряємо, чи настав час на хвилинку спокою.
    _restTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _restTicker?.cancel();
    super.dispose();
  }

  /// PWA-ярлики з меню встановленого застосунку (?open=reader тощо).
  void _openShortcut() {
    final target = Uri.base.queryParameters['open'];
    if (target == null || target.isEmpty) return;
    final screen = switch (target) {
      'reader' => const ReaderScreen(),
      'review' => const ReviewScreen(),
      'packs' => const WordPacksScreen(),
      'myPacks' => const MyPacksScreen(),
      'alphabet' => const AlphabetScreen(),
      'stories' => const StoriesScreen(),
      'library' => const LibraryScreen(),
      _ => null,
    };
    if (screen == null) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final wide = screenSizeOf(context) != ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Складуки 🦉'),
        leadingWidth: 64,
        leading: Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: ProfileAvatar(radius: 16),
          ),
        ),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: Speech.muted,
            builder: (context, muted, _) => IconButton(
              tooltip: muted ? 'Увімкнути звук' : 'Вимкнути звук',
              icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
              onPressed: () => Speech.setMuted(!muted),
            ),
          ),
          IconButton(
            tooltip: 'Голос',
            icon: const Icon(Icons.record_voice_over_rounded),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const VoiceScreen())),
          ),
          IconButton(
            tooltip: 'Досягнення',
            icon: Badge(
              isLabelVisible: settings.freshAchievementCount > 0,
              label: Text('${settings.freshAchievementCount}'),
              backgroundColor: AppColors.coral,
              child: const Icon(Icons.emoji_events_outlined),
            ),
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
          maxWidth: 1000,
          child: LayoutBuilder(
            builder: (context, c) {
              final cards = _cards(context, settings, dense: !wide);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.all(wide ? 28 : 18),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🦉', style: TextStyle(fontSize: wide ? 96 : 76)),
                        const SizedBox(height: 10),
                        if (settings.streakDays > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.coral.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 22)),
                                const SizedBox(width: 8),
                                Text('${settings.streakDays} дн. поспіль',
                                    style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.coral)),
                                if (settings.streakBonus > 0) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.teal,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text('×${settings.streakBonus + 1}',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          settings.profileCount > 1
                              ? '${settings.activeProfile.emoji} ${settings.activeProfile.name}, обери гру 👇'
                              : 'Привіт! Обери гру 👇',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 14),
                        _DailyStrip(settings: settings),
                        if (settings.restNeeded) ...[
                          const SizedBox(height: 12),
                          _RestBanner(
                            minutes: settings.sessionMinutes,
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const RestScreen())),
                          ),
                        ],
                        const SizedBox(height: 20),
                        if (c.maxWidth >= 680)
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 2.3,
                            children: _cards(context, settings, dense: false),
                          )
                        else
                          Column(
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                SizedBox(height: 112, child: cards[i]),
                                if (i < cards.length - 1) const SizedBox(height: 14),
                              ],
                            ],
                          ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _cards(BuildContext context, AppSettings s, {required bool dense}) {
    return [
      _SectionCard(
        emoji: '📖',
        title: 'Читання',
        subtitle: 'Склади, слова, мапа пригод',
        color: AppColors.coral,
        stars: s.totalStars,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReadingHub())),
      ),
      _SectionCard(
        emoji: '🔤',
        title: 'Азбука',
        subtitle: 'Літери, звуки, віршики',
        color: AppColors.teal,
        stars: s.lettersLearned,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlphabetScreen())),
      ),
      _SectionCard(
        emoji: '🔢',
        title: 'Лічба',
        subtitle: 'Цифри, рахунок, задачі',
        color: AppColors.grape,
        stars: s.numbersLearned,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MathScreen())),
      ),
      _SectionCard(
        emoji: '📚',
        title: 'Казки',
        subtitle: 'Читаємо разом',
        color: AppColors.sky,
        stars: s.storiesRead,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StoriesScreen())),
      ),
      _SectionCard(
        emoji: '📖',
        title: 'Читалка',
        subtitle: 'Тексти з питанням і темпом',
        color: const Color(0xFF2F9E7E),
        stars: s.textsRead,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReaderScreen())),
      ),
      _SectionCard(
        emoji: '🔁',
        title: 'Повторювач',
        subtitle: s.dueReviewCount == 0
            ? 'На сьогодні все повторено'
            : 'Сьогодні чекає ${s.dueReviewCount} слів',
        color: const Color(0xFF5C7CFA),
        stars: 0,
        badge: s.dueReviewCount == 0 ? '✅' : '🔁 ${s.dueReviewCount}',
        dense: dense,
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen())),
      ),
      _SectionCard(
        emoji: '🎒',
        title: 'Набори',
        subtitle: 'Слова про дім, тварин, одяг',
        color: const Color(0xFFE8843C),
        stars: s.wordsKnown,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WordPacksScreen())),
      ),
      _SectionCard(
        emoji: '🗃️',
        title: 'Бібліотека',
        subtitle: 'Словник, загадки, прописи, свята',
        color: const Color(0xFFFFA94D),
        stars: s.librarySectionsVisited,
        dense: dense,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen())),
      ),
    ];
  }
}

class _DailyStrip extends StatelessWidget {
  const _DailyStrip({required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final goal = settings.dailyGoal;
    final done = settings.wordsToday;
    final ratio = goal <= 0 ? 0.0 : (done / goal).clamp(0.0, 1.0);
    final reached = settings.goalReached;
    final days = settings.series(7);
    final active = days.where((d) => d.total > 0).length;
    final ink = AppColors.inkOf(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: (reached ? AppColors.teal : AppColors.coral).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                    color: reached ? AppColors.teal : AppColors.coral,
                    backgroundColor: ink.withValues(alpha: 0.1),
                  ),
                ),
                Text('$done',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: reached ? AppColors.teal : AppColors.coral)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reached
                      ? 'Мета дня виконана! 🎉'
                      : 'Щоденна мета: $goal слів · лишилось ${goal - done}',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: reached ? AppColors.teal : ink),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < days.length; i++) ...[
                      Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: days[i].total > 0
                              ? AppColors.grape.withValues(alpha: 0.85)
                              : ink.withValues(alpha: 0.1),
                          border: Border.all(
                            color: i == days.length - 1 ? ink : Colors.transparent,
                            width: 1.6,
                          ),
                        ),
                      ),
                      if (i < days.length - 1) const SizedBox(width: 7),
                    ],
                    const SizedBox(width: 10),
                    Text('$active/7 дн.',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: ink.withValues(alpha: 0.7))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.stars,
    required this.onTap,
    required this.dense,
    this.badge,
  });
  final String emoji, title, subtitle;
  final Color color;
  final int stars;
  final String? badge;
  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return TapTile(
      color: color,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Text(emoji, style: TextStyle(fontSize: dense ? 42 : 52)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: dense ? 21 : 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: dense ? 13 : 14,
                          color: Colors.white.withValues(alpha: 0.9))),
                ],
              ),
            ),
            if (badge != null || stars > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(badge ?? '⭐ $stars',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Нагадування, що час подбати про оченята.
class _RestBanner extends StatelessWidget {
  const _RestBanner({required this.minutes, required this.onTap});
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapTile(
      color: AppColors.teal,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Text('🌿', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Ви читаєте вже $minutes хвилин — зробимо хвилинку спокою',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
            const Icon(Icons.self_improvement_rounded, color: Colors.white, size: 26),
          ],
        ),
      ),
    );
  }
}
