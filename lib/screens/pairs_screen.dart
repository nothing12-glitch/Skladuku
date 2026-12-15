import 'dart:math';

import 'package:flutter/material.dart';

import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class _Pair {
  const _Pair(this.word, this.emoji, this.letter, this.letterName, this.options);
  final String word;
  final String emoji;
  final String letter;
  final String letterName;
  final List<String> options;
}

const _pairs = <_Pair>[
  _Pair('Бджола', '🐝', 'Б', 'Бе', ['Б', 'П', 'В', 'Г']),
  _Pair('Ведмідь', '🐻', 'В', 'Ве', ['В', 'Ф', 'Б', 'У']),
  _Pair('Гарбуз', '🎃', 'Г', 'Ге', ['Г', 'Х', 'К', 'П']),
  _Pair('Диня', '🍈', 'Д', 'Де', ['Д', 'Т', 'З', 'Л']),
  _Pair('Жабка', '🐸', 'Ж', 'Же', ['Ж', 'З', 'Ч', 'Ш']),
  _Pair('Зайчик', '🐰', 'З', 'Зе', ['З', 'С', 'Ж', 'Ц']),
  _Pair('Кіт', '🐱', 'К', 'Ка', ['К', 'Х', 'Г', 'Т']),
  _Pair('Лисиця', '🦊', 'Л', 'Ел', ['Л', 'М', 'Н', 'П']),
  _Pair('Малина', '🍇', 'М', 'Ем', ['М', 'Н', 'Л', 'В']),
  _Pair('Сонце', '☀️', 'С', 'Ес', ['С', 'З', 'Ш', 'Т']),
  _Pair('Тигр', '🐯', 'Т', 'Те', ['Т', 'Д', 'П', 'К']),
  _Pair('Черешня', '🍒', 'Ч', 'Че', ['Ч', 'Ц', 'Ш', 'Щ']),
];

class PairsScreen extends StatefulWidget {
  const PairsScreen({super.key});
  @override
  State<PairsScreen> createState() => _PairsScreenState();
}

class _PairsScreenState extends State<PairsScreen> {
  final Random _rnd = Random();
  late List<_Pair> _order;
  List<String> _options = const [];
  int _index = 0;
  int _clean = 0;
  bool _roundClean = true;
  bool _locked = false;
  bool _done = false;
  String? _picked;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  void _restart() {
    _order = List<_Pair>.from(_pairs)..shuffle(_rnd);
    _index = 0;
    _clean = 0;
    _done = false;
    _startRound();
  }

  void _startRound() {
    _picked = null;
    _locked = false;
    _roundClean = true;
    _options = List<String>.from(_order[_index].options)..shuffle(_rnd);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Speech.say('${_order[_index].word}. На яку літеру починається?');
      }
    });
  }

  void _tap(String l) {
    if (_locked || _done) return;
    final cur = _order[_index];
    if (l == cur.letter) {
      setState(() {
        _picked = l;
        _locked = true;
        if (_roundClean) _clean++;
      });
      Speech.say('${cur.letterName}. Правильно! ${cur.word} починається на ${cur.letterName}.');
      Future.delayed(const Duration(milliseconds: 1700), () {
        if (!mounted) return;
        setState(() {
          _index++;
          if (_index >= _order.length) {
            _done = true;
          } else {
            _startRound();
          }
        });
      });
    } else {
      setState(() {
        _picked = l;
        _roundClean = false;
      });
      Speech.playError();
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _picked = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final cur = _done ? null : _order[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Знайди пару 🧩')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 720,
          child: _done
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🦉', style: TextStyle(fontSize: 96)),
                    const SizedBox(height: 12),
                    Text('Усі пари знайдено!',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text('З першої спроби: $_clean з ${_pairs.length} ⭐',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => setState(_restart),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Грати ще'),
                    ),
                  ],
                )
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Chip(label: Text('Питання ${_index + 1} / ${_order.length}')),
                          const SizedBox(width: 8),
                          Chip(label: Text('⭐ $_clean')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(cur!.emoji, style: const TextStyle(fontSize: 110)),
                      const SizedBox(height: 4),
                      IconButton(
                        tooltip: 'Прослухати ще раз',
                        icon: const Icon(Icons.volume_up_rounded, size: 34),
                        onPressed: () => Speech.say('${cur.word}. На яку літеру починається?'),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 1.9,
                          children: [
                            for (final l in _options)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                decoration: BoxDecoration(
                                  color: _picked == l
                                      ? (l == cur.letter ? AppColors.teal : AppColors.coral)
                                      : AppColors.paperOf(context),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: ink.withValues(alpha: 0.15),
                                    width: 2,
                                  ),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () => _tap(l),
                                    child: Center(
                                      child: Text(
                                        l,
                                        style: TextStyle(
                                          fontSize: 46,
                                          fontWeight: FontWeight.w900,
                                          color: _picked == l ? Colors.white : ink,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
