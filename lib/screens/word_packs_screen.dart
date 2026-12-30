import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import 'my_packs_screen.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../syllables.dart';
import '../theme.dart';
import '../widgets.dart';
import '../word_packs.dart';

/// Тематичні набори слів: 8 світів дитини, 112 нових слів.
class WordPacksScreen extends StatelessWidget {
  const WordPacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cols = gridColumns(context, compact: 2, medium: 3, expanded: 4);
    final known = s.wordsKnown;

    return Scaffold(
      appBar: AppBar(title: const Text('Набори слів 🎒')),
      body: AdaptiveWidth(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: packWordCount == 0 ? 0 : known / packWordCount,
                minHeight: 12,
                color: AppColors.teal,
                backgroundColor: AppColors.teal.withValues(alpha: 0.14),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              known >= packWordCount
                  ? 'Ти знаєш усі $packWordCount слів! 🏆'
                  : 'Вивчено $known із $packWordCount слів · '
                      '+$newPackWords нових поруч із основним словником',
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
                if (s.customPackCount > 0)
                  TapTile(
                    color: const Color(0xFFE64980),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MyPacksScreen())),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('💛', style: TextStyle(fontSize: 40)),
                          const SizedBox(height: 8),
                          const Text('Мої набори',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Text('${s.customWordTotal} ваших слів',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.92))),
                        ],
                      ),
                    ),
                  ),
                for (final p in wordPacks)
                  TapTile(
                    color: packColor(p.id),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => WordPackScreen(pack: p))),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(p.emoji, style: const TextStyle(fontSize: 40)),
                          const SizedBox(height: 8),
                          Text(p.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Flexible(
                            child: Text(p.subtitle,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.92))),
                          ),
                          const SizedBox(height: 8),
                          Builder(builder: (_) {
                            final done = s.packWordsDone(p.words.map((w) => w.text));
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('$done/${p.words.length}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white)),
                            );
                          }),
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
}

/// Стабільний колір набору з палітри застосунку.
Color packColor(String id) {
  const palette = [
    AppColors.coral,
    AppColors.teal,
    AppColors.sky,
    AppColors.grape,
    Color(0xFFE8843C),
    Color(0xFF2F9E7E),
    Color(0xFF5C7CFA),
    Color(0xFFC2255C),
  ];
  final sum = id.codeUnits.fold(0, (a, b) => a + b);
  return palette[sum % palette.length];
}

class WordPackScreen extends StatefulWidget {
  const WordPackScreen({super.key, required this.pack});
  final WordPack pack;

  @override
  State<WordPackScreen> createState() => _WordPackScreenState();
}

class _WordPackScreenState extends State<WordPackScreen> {
  bool _syllables = true;
  int _playing = -1;

  WordPack get pack => widget.pack;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  Future<void> _tour() async {
    final s = context.read<AppSettings>();
    for (var i = 0; i < pack.words.length; i++) {
      if (!mounted) return;
      setState(() => _playing = i);
      final w = pack.words[i];
      s.markWordKnown(w.text);
      await Speech.say(w.text, rate: s.speechRate);
    }
    if (!mounted) return;
    setState(() => _playing = -1);
  }

  void _tap(int i) {
    final w = pack.words[i];
    final s = context.read<AppSettings>();
    s.markWordKnown(w.text);
    Speech.say(w.text, rate: s.speechRate);
    setState(() => _playing = i);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cols = gridColumns(context, compact: 2, medium: 3, expanded: 4);
    final done = s.packWordsDone(pack.words.map((w) => w.text));

    return Scaffold(
      appBar: AppBar(
        title: Text('${pack.emoji} ${pack.title}'),
        actions: [
          IconButton(
            tooltip: _syllables ? 'Слова цілком' : 'Слова складами',
            icon: Icon(_syllables
                ? Icons.text_fields_rounded
                : Icons.horizontal_split_rounded),
            onPressed: () => setState(() => _syllables = !_syllables),
          ),
        ],
      ),
      body: AdaptiveWidth(
        maxWidth: 1000,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      done == pack.words.length
                          ? 'Цілий набір твій! ⭐'
                          : '$done із ${pack.words.length} слів вивчено',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: _playing == -1 ? _tour : Speech.stop,
                    icon: Icon(_playing == -1
                        ? Icons.play_circle_outline_rounded
                        : Icons.stop_circle_outlined),
                    label: Text(_playing == -1 ? 'Пройдься набором' : 'Достатньо'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.count(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                crossAxisCount: cols,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
                children: [
                  for (var i = 0; i < pack.words.length; i++)
                    _card(s, pack.words[i], i),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(AppSettings s, Word w, int i) {
    final known = s.isWordKnown(w.text);
    final active = i == _playing;
    final color = active ? AppColors.sky : packColor(pack.id);
    return TapTile(
      color: color,
      onTap: () => _tap(i),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(w.emoji, style: const TextStyle(fontSize: 38)),
            const SizedBox(height: 8),
            Text(
              _syllables ? hyphenated(w.text) : w.text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: w.syllables.length > 2 ? 17 : 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(known ? '⭐ знаю' : '${w.level} скл.',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.92))),
          ],
        ),
      ),
    );
  }
}
