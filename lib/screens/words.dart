import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../data.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';
import '../widgets.dart';

class WordsScreen extends StatefulWidget {
  const WordsScreen({super.key, this.words, this.levelId});
  final List<Word>? words;
  final int? levelId;
  @override
  State<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends State<WordsScreen> {
  final _controller = PageController(viewportFraction: 0.92);
  final Set<String> _read = {};
  int? _level;
  bool _rewarded = false;

  List<Word> get _all => widget.words ?? words;
  List<int> get _levels => _all.map((w) => w.level).toSet().toList()..sort();
  int get _currentLevel => _level ?? _levels.first;
  List<Word> get _list => _all.where((w) => w.level == _currentLevel).toList();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setLevel(int l) {
    setState(() => _level = l);
    if (_controller.hasClients) _controller.jumpToPage(0);
  }

  void _markRead(Word w) {
    _read.add(w.text);
    final id = widget.levelId;
    if (id != null && !_rewarded && _all.every((x) => _read.contains(x.text))) {
      _rewarded = true;
      final s = context.read<AppSettings>();
      if (s.getLevelStars(id) < 3) s.setLevelStars(id, 3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return Scaffold(
      appBar: AppBar(title: const Text('Читаємо слова')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final l in _levels)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label:
                        Text(switch (l) { 1 => '1 склад', 2 => '2 склади', _ => '3+ склади' }),
                    selected: _currentLevel == l,
                    onSelected: (_) => _setLevel(l),
                  ),
                ),
            ],
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: list.length,
              itemBuilder: (_, i) => _WordCard(
                key: ValueKey(list[i].text),
                word: list[i],
                onRead: _markRead,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('Гортай картки вбік 👉', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _WordCard extends StatefulWidget {
  const _WordCard({super.key, required this.word, required this.onRead});
  final Word word;
  final ValueChanged<Word> onRead;
  @override
  State<_WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<_WordCard> {
  final Set<int> _tapped = {};
  bool _done = false;

  static const _chipColors = [
    AppColors.coral, AppColors.teal, AppColors.grape, AppColors.sky,
  ];

  Future<void> _say(String s) =>
      Speech.say(s, rate: context.read<AppSettings>().speechRate);

  Future<void> _tapSyllable(int i) async {
    setState(() => _tapped.add(i));
    context.read<AppSettings>().addSyllablesHeard(1);
    await _say(widget.word.text);
    if (!mounted) return;
    if (_tapped.length == widget.word.syllables.length) {
      await _finish(speak: false);
    }
  }

  Future<void> _finish({bool speak = true}) async {
    if (!mounted) return;
    if (speak) await _say(widget.word.text);
    if (!mounted || _done) return;
    setState(() => _done = true);
    context.read<AppSettings>().addWordRead();
    context.read<AppSettings>().addSyllablesHeard(widget.word.syllables.length);
    widget.onRead(widget.word);
    checkAchievements(context);
  }

  @override
  Widget build(BuildContext context) {
    final upper = context.watch<AppSettings>().upperCase;
    final scheme = Theme.of(context).colorScheme;
    final w = widget.word;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Card(
        elevation: 0,
        color: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(w.emoji, style: const TextStyle(fontSize: 88)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < w.syllables.length; i++)
                    SizedBox(
                      width: 96,
                      height: 72,
                      child: TapTile(
                        color: _chipColors[i % _chipColors.length]
                            .withValues(alpha: _tapped.contains(i) ? 1 : 0.25),
                        onTap: () => _tapSyllable(i),
                        child: Text(
                          upper ? w.syllables[i].toUpperCase() : w.syllables[i],
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: _tapped.contains(i) ? AppColors.ink : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    for (var i = 0; i < w.syllables.length; i++) {
                      _tapped.add(i);
                    }
                  });
                  _finish();
                },
                icon: const Text('🔊'),
                label: const Text('Прослухати слово'),
              ),
              const SizedBox(height: 12),
              AnimatedOpacity(
                opacity: _done ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                child: const Text('Молодець! ⭐',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
