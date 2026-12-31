import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../custom_packs.dart';
import '../parent_gate.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';
import '../widgets.dart';
import '../word_packs.dart';
import 'word_packs_screen.dart';

/// Пам'ятні набори — слова, які додали батьки: домашні імена, ласкаві слова,
/// лексика бабусі. Працюють так само, як і всі інші набори.
class MyPacksScreen extends StatefulWidget {
  const MyPacksScreen({super.key});

  @override
  State<MyPacksScreen> createState() => _MyPacksScreenState();
}

class _MyPacksScreenState extends State<MyPacksScreen> {
  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  WordPack _asPack(CustomPack cp) => WordPack(
        id: cp.id,
        emoji: cp.emoji,
        title: cp.title,
        subtitle: 'Ваш набір · ${cp.words.length} слів',
        words: cp.words.map((w) => w.asWord).toList(growable: false),
      );

  Future<void> _edit([CustomPack? existing]) async {
    final ok = await askParentGate(context);
    if (!ok || !mounted) return;
    final s = context.read<AppSettings>();
    final saved = await showModalBottomSheet<CustomPack>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _PackEditor(
        existing: existing,
        taken: s.customPacks.map((p) => p.id).toSet(),
      ),
    );
    if (saved == null || !mounted) return;
    await s.saveCustomPack(saved);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(existing == null
            ? '💛 Набір «${saved.title}» готовий — ${saved.words.length} слів'
            : '✏️ Оновили «${saved.title}»'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _delete(CustomPack cp) async {
    final s = context.read<AppSettings>();
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Видалити «${cp.title}»?'),
        content: Text('Слова зникнуть із повторювача та статистики. '
            'Прогрес дитини лишиться.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Ні')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Так')),
        ],
      ),
    );
    if (sure == true) await s.deleteCustomPack(cp.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final packs = s.customPacks;
    final cols = gridColumns(context, compact: 2, medium: 3, expanded: 4);

    return Scaffold(
      appBar: AppBar(title: const Text('Мої набори 💛')),
      floatingActionButton: packs.length < maxCustomPacks
          ? FloatingActionButton.extended(
              onPressed: _edit,
              backgroundColor: AppColors.coral,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Додати набір'),
            )
          : null,
      body: AdaptiveWidth(
        maxWidth: 1000,
        child: packs.isEmpty
            ? _empty()
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
                children: [
                  Text(
                    '${s.customPackCount} своїх наборів · ${s.customWordTotal} слів '
                    'у повторювачі разом із книжковими',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: cols,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.92,
                    children: [
                      for (final cp in packs)
                        TapTile(
                          color: packColor(cp.id),
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => WordPackScreen(pack: _asPack(cp)))),
                          onLongPress: () => _edit(cp),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(cp.emoji, style: const TextStyle(fontSize: 40)),
                                const SizedBox(height: 8),
                                Text(cp.title,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white)),
                                const SizedBox(height: 6),
                                Text(
                                  '${s.packWordsDone(cp.words.map((w) => w.text))}/${cp.words.length}',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white.withValues(alpha: 0.92)),
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () => _delete(cp),
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                  label: const Text('Прибрати'),
                                  style: TextButton.styleFrom(
                                      foregroundColor: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _empty() => ListView(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 96),
        children: [
          const Text('💛', textAlign: TextAlign.center, style: TextStyle(fontSize: 76)),
          const SizedBox(height: 12),
          Text('Свої слова',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(
            'Додайте те, що важливо саме у вашій родині: кличку собаки, імена '
            'бабусів і дідусів, улюблену страву, слово «диванчик» із бабусиної '
            'розмови. Сова вимовлятиме їх так само, як і всі інші склади, '
            'і поставить у чергу повторення.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 15, height: 1.4, color: AppColors.inkOf(context).withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 18),
          const Text('Як писати: одне слово у рядку, поруч можна емоджі — «Рикі 🐕».',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5)),
          const SizedBox(height: 8),
          Center(
            child: FilledButton.icon(
              onPressed: _edit,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Створити перший набір'),
            ),
          ),
        ],
      );
}

class _PackEditor extends StatefulWidget {
  const _PackEditor({this.existing, required this.taken});
  final CustomPack? existing;
  final Set<String> taken;

  @override
  State<_PackEditor> createState() => _PackEditorState();
}

class _PackEditorState extends State<_PackEditor> {
  late final TextEditingController _title;
  late final TextEditingController _words;
  String _emoji = customPackEmojis.first;
  List<String> _lines = const [];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _words = TextEditingController(
        text: e == null ? '' : e.words.map((w) => w.emoji.isEmpty ? w.text : '${w.text} ${w.emoji}').join('\n'));
    _emoji = e?.emoji ?? customPackEmojis.first;
    _recount();
  }

  @override
  void dispose() {
    _title.dispose();
    _words.dispose();
    super.dispose();
  }

  void _recount() {
    final accepted = _parse().map((w) => w.text).toList();
    setState(() => _lines = accepted);
  }

  List<CustomWord> _parse() {
    final out = <CustomWord>[];
    final seen = <String>{};
    for (final line in _words.text.split('\n')) {
      final word = parseWordEntry(line);
      if (!isUsableWord(word.text) || seen.contains(word.text)) continue;
      seen.add(word.text);
      out.add(word);
      if (out.length >= maxPackWords) break;
    }
    return out;
  }

  void _save() {
    final words = _parse();
    final title = _title.text.trim();
    if (title.isEmpty || words.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Напишіть назву і хоча б одне слово 🙂')),
      );
      return;
    }
    final pack = CustomPack(
      id: widget.existing?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      emoji: _emoji,
      title: title,
      words: words,
    );
    Navigator.pop(context, pack);
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveWidth(
      maxWidth: 620,
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 4, 22, 22 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.existing == null ? 'Новий пам\'ятний набір' : 'Переробити набір',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              maxLength: 28,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Назва набору', hintText: 'Наша родина', counterText: ''),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in customPackEmojis)
                  ChoiceChip(
                    label: Text(e, style: const TextStyle(fontSize: 20)),
                    selected: _emoji == e,
                    onSelected: (_) => setState(() => _emoji = e),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _words,
              maxLines: 7,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Слова (один на рядок)',
                hintText: 'Рикі 🐕\nбаба Настя\nмлинці 🥞',
                alignLabelWithHint: true,
              ),
              onChanged: (_) => _recount(),
            ),
            const SizedBox(height: 6),
            Text(
              _lines.isEmpty
                  ? 'Ще нічого не впізнали: потрібні слова українською, 2-30 літер.'
                  : 'Прийнято ${_lines.length} слів: ${_lines.take(6).join(', ')}'
                      '${_lines.length > 6 ? '…' : ''}',
              style: TextStyle(
                  fontSize: 13,
                  color: _lines.isEmpty
                      ? AppColors.coral
                      : AppColors.teal),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                      onPressed: _lines.isEmpty || _title.text.trim().isEmpty ? null : _save,
                      child: const Text('Зберегти 💾')),
                ),
                const SizedBox(width: 12),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Скасувати')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
