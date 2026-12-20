import 'package:flutter/material.dart';

import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class _Word {
  const _Word(this.word, this.emoji);
  final String word;
  final String emoji;
}

class _Category {
  const _Category(this.name, this.emoji, this.words);
  final String name;
  final String emoji;
  final List<_Word> words;
}

const _categories = <_Category>[
  _Category('Тварини', '🐾', [
    _Word('кіт', '🐱'), _Word('пес', '🐶'), _Word('лисиця', '🦊'), _Word('ведмідь', '🐻'),
    _Word('зайчик', '🐰'), _Word('бджола', '🐝'), _Word('риба', '🐟'), _Word('птах', '🐦'),
  ]),
  _Category('Їжа', '🍎', [
    _Word('яблуко', '🍎'), _Word('хліб', '🍞'), _Word('молоко', '🥛'), _Word('сир', '🧀'),
    _Word('малина', '🍇'), _Word('гарбуз', '🎃'), _Word('мед', '🍯'), _Word('диня', '🍈'),
  ]),
  _Category('Родина', '👨‍👩‍', [
    _Word('мама', '👩'), _Word('тато', '👨'), _Word('баба', '👵'), _Word('дід', '👴'),
    _Word('сестра', '👧'), _Word('брат', '👦'), _Word('доня', '🧒'), _Word('син', '👶'),
  ]),
  _Category('Природа', '🌳', [
    _Word('сонце', '☀️'), _Word('місяць', '🌙'), _Word('зірка', '⭐'), _Word('дощ', '🌧️'),
    _Word('сніг', '❄️'), _Word('квітка', '🌸'), _Word('ліс', '🌳'), _Word('гора', '⛰️'),
  ]),
  _Category('Дім', '🏠', [
    _Word('дім', '🏠'), _Word('стіл', '🪑'), _Word('ліжко', '🛏️'), _Word('книга', '📖'),
    _Word('чашка', '☕'), _Word('лампа', '💡'), _Word('двері', '🚪'), _Word('вікно', '🪟'),
  ]),
  _Category('Транспорт', '🚗', [
    _Word('авто', '🚗'), _Word('поїзд', '🚂'), _Word('літак', '✈️'), _Word('човен', '⛵'),
    _Word('велосипед', '🚲'), _Word('ракета', '🚀'), _Word('трактор', '🚜'), _Word('автобус', '🚌'),
  ]),
];

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});
  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  int _cat = -1;
  String _query = '';
  String? _last;
  final Set<String> _learned = {};

  List<_Word> get _visible {
    final all = _cat < 0
        ? _categories.expand((c) => c.words).toList()
        : _categories[_cat].words;
    if (_query.trim().isEmpty) return all;
    final q = _query.trim().toLowerCase();
    return all.where((w) => w.word.toLowerCase().contains(q)).toList();
  }

  void _tap(_Word w) {
    setState(() {
      _last = w.word;
      _learned.add(w.word);
    });
    Speech.say(w.word);
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final cols = gridColumns(context, compact: 2, medium: 3, expanded: 4);
    final words = _visible;

    return Scaffold(
      appBar: AppBar(title: const Text('Словник 🖼️')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 1000,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Знайти слово…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    filled: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('Усі'),
                        selected: _cat < 0,
                        onSelected: (_) => setState(() => _cat = -1),
                      ),
                    ),
                    for (var i = 0; i < _categories.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${_categories[i].emoji} ${_categories[i].name}'),
                          selected: _cat == i,
                          onSelected: (_) => setState(() => _cat = i),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Chip(label: Text('Вивчено: ${_learned.length}')),
                    const Spacer(),
                    Text('${words.length} слів',
                        style: TextStyle(color: ink.withValues(alpha: 0.6), fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Expanded(
                child: words.isEmpty
                    ? Center(
                        child: Text('Нічого не знайдено 🔍',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.05,
                        ),
                        itemCount: words.length,
                        itemBuilder: (_, i) {
                          final w = words[i];
                          final active = _last == w.word;
                          final done = _learned.contains(w.word);
                          return GestureDetector(
                            onTap: () => _tap(w),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.teal.withValues(alpha: 0.2)
                                    : AppColors.paperOf(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: active
                                      ? AppColors.teal
                                      : (done ? AppColors.teal.withValues(alpha: 0.5) : ink.withValues(alpha: 0.12)),
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(w.emoji, style: const TextStyle(fontSize: 44)),
                                  const SizedBox(height: 6),
                                  Text(w.word,
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: active ? AppColors.teal : ink)),
                                  const SizedBox(height: 2),
                                  Icon(done ? Icons.check_circle_rounded : Icons.volume_up_rounded,
                                      size: 18,
                                      color: done ? AppColors.teal : ink.withValues(alpha: 0.4)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
