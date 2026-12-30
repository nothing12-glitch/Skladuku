import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profiles.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';

/// Кругла аватарка активної дитини.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.radius = 15, this.onTap});
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final p = s.activeProfile;
    return GestureDetector(
      onTap: onTap ?? () => openProfileSheet(context),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: profileColor(p.id).withValues(alpha: 0.22),
        child: Text(p.emoji, style: TextStyle(fontSize: radius)),
      ),
    );
  }
}

/// Перемикання та керування дітьми.
Future<void> openProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ProfileSheet(),
  );
}

class _ProfileSheet extends StatelessWidget {
  const _ProfileSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final profiles = s.profiles;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🧒', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Хто сьогодні грає?',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                      Text('Разом у сім\'ї ⭐ ${s.familyStars}',
                          style: TextStyle(
                              fontSize: 13,
                              color: AppColors.inkOf(context).withValues(alpha: 0.7))),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Додати дитину',
                  onPressed: () => _edit(context, null),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final p in profiles)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: p.id == s.activeProfileId
                              ? profileColor(p.id)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: profileColor(p.id).withValues(alpha: 0.22),
                        child: Text(p.emoji, style: const TextStyle(fontSize: 20)),
                      ),
                      title: Text(p.name,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text(
                          '⭐ ${s.starsOf(p.id)} · 🔥 ${s.streakOf(p.id)} дн. · 📖 ${s.textsReadOf(p.id)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (p.id == s.activeProfileId)
                            const Icon(Icons.check_circle_rounded, color: AppColors.teal),
                          IconButton(
                            tooltip: 'Перейменувати',
                            onPressed: () => _edit(context, p),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          if (profiles.length > 1)
                            IconButton(
                              tooltip: 'Прибрати',
                              onPressed: () => _confirmDelete(context, p),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                        ],
                      ),
                      onTap: () async {
                        await s.switchProfile(p.id);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        Speech.say('${p.name}, привіт!');
                      },
                    ),
                ],
              ),
            ),
            if (profiles.length == 1)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Додайте другу дитину — кожна матиме власні зірочки, серійку та прочитані казки.',
                  style: TextStyle(
                      fontSize: 13,
                      color: AppColors.inkOf(context).withValues(alpha: 0.7)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, ChildProfile? existing) async {
    final s = context.read<AppSettings>();
    var emoji = existing?.emoji ?? profileEmojis.first;
    final controller = TextEditingController(text: existing?.name ?? '');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          title: Text(existing == null ? 'Нова дитина' : 'Перейменувати'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 16,
                decoration: const InputDecoration(labelText: 'Ім\'я або нік'),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final e in profileEmojis)
                    GestureDetector(
                      onTap: () => setState(() => emoji = e),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: e == emoji
                            ? AppColors.coral.withValues(alpha: 0.35)
                            : Colors.black12,
                        child: Text(e, style: const TextStyle(fontSize: 20)),
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Скасувати'),
            ),
            FilledButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (existing == null) {
                  await s.addProfile(name.isEmpty ? 'Дитина' : name, emoji);
                } else {
                  await s.updateProfile(existing.id, name: name, emoji: emoji);
                }
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: Text(existing == null ? 'Додати' : 'Зберегти'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, ChildProfile p) async {
    final s = context.read<AppSettings>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Прибрати ${p.name}?'),
        content: Text('Прогрес ${p.name} (⭐ ${s.starsOf(p.id)}, '
            '📖 ${s.textsReadOf(p.id)}) буде видалено назавжди.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Залишити')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Прибрати')),
        ],
      ),
    );
    if (ok == true) await s.deleteProfile(p.id);
  }
}
