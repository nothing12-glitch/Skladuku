import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../responsive.dart';
import '../settings.dart';
import '../theme.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppSettings>().setFreshAchievements(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final unlocked = achievements.where((a) => a.check(s)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Досягнення 🏅')),
      body: SingleChildScrollView(
        child: AdaptiveWidth(
          maxWidth: 1100,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Center(
                  child: Chip(
                    label: Text('Відкрито: $unlocked / ${achievements.length}',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: gridColumns(context, compact: 2, medium: 3, expanded: 4),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    for (final a in achievements)
                      _BadgeCard(achievement: a, unlocked: a.check(s)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.achievement, required this.unlocked});
  final Achievement achievement;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: unlocked
            ? AppColors.teal.withValues(alpha: 0.15)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: unlocked ? AppColors.teal : scheme.outlineVariant,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(unlocked ? achievement.emoji : '🔒',
              style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 6),
          Text(achievement.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: unlocked
                      ? scheme.onSurface
                      : scheme.onSurface.withValues(alpha: 0.5))),
          const SizedBox(height: 4),
          Text(achievement.desc,
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 12, color: scheme.onSurface.withValues(alpha: 0.6))),
        ],
      ),
    );
  }
}
