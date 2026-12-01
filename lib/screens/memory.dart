import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../data.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';

class _Pair {
  _Pair(this.syllable, this.emoji, this.word);
  final String syllable;
  final String emoji;
  final String word;
}

class _MemCard {
  _MemCard(this.id, this.pairId, this.content, this.isText, this.word);
  final int id;
  final int pairId;
  final String content;
  final bool isText;
  final String word;
  bool flipped = false;
  bool matched = false;
}

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key, this.levelId});
  final int? levelId;
  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  final _rnd = Random();
  List<_MemCard> _cards = [];
  int? _first;
  bool _lock = false;
  int _moves = 0;
  int _seconds = 0;
  bool _won = false;
  bool _sound = true;
  int _stars = 0;
  Timer? _timer;

  int get _pairs => switch (widget.levelId) {
        19 || 20 => 4,
        21 || 22 => 6,
        _ => 8,
      };

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_won) setState(() => _seconds++);
    });
  }

  void _newGame() {
    final seen = <String>{};
    final pool = <_Pair>[];
    for (final w in words) {
      if (w.syllables.length < 2) continue;
      if (seen.add(w.syllables.first)) {
        pool.add(_Pair(w.syllables.first, w.emoji, w.text));
      }
    }
    pool.shuffle(_rnd);
    final pairs = pool.take(_pairs).toList();
    final cards = <_MemCard>[];
    var id = 0;
    for (var p = 0; p < pairs.length; p++) {
      cards.add(_MemCard(id++, p, pairs[p].syllable, true, pairs[p].word));
      cards.add(_MemCard(id++, p, pairs[p].emoji, false, pairs[p].word));
    }
    cards.shuffle(_rnd);
    setState(() {
      _cards = cards;
      _first = null;
      _lock = false;
      _moves = 0;
      _seconds = 0;
      _won = false;
      _stars = 0;
    });
    _startTimer();
  }

  Future<void> _say(String s) async {
    if (!_sound) return;
    await Speech.say(s, rate: context.read<AppSettings>().speechRate);
  }

  void _tapCard(int i) {
    if (_lock || _won) return;
    final c = _cards[i];
    if (c.matched || c.flipped) return;
    setState(() => c.flipped = true);
    if (c.isText) _say(c.content);
    if (_first == null) {
      _first = i;
      return;
    }
    final firstIdx = _first!;
    _first = null;
    setState(() => _moves++);
    final a = _cards[firstIdx];
    if (a.pairId == c.pairId) {
      setState(() {
        a.matched = true;
        c.matched = true;
      });
      HapticFeedback.lightImpact();
      _say(c.word);
      if (_cards.every((x) => x.matched)) _win();
    } else {
      _lock = true;
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          a.flipped = false;
          c.flipped = false;
          _lock = false;
        });
      });
    }
  }

  void _win() {
    _timer?.cancel();
    final p = _pairs;
    final stars = _moves <= p + 2 ? 3 : (_moves <= p + 5 ? 2 : 1);
    setState(() {
      _won = true;
      _stars = stars;
    });
    final s = context.read<AppSettings>();
    s.addMemoryWin();
    if (stars == 3) s.addMemorySmartWin();
    final id = widget.levelId;
    if (id != null && stars > s.getLevelStars(id)) {
      s.setLevelStars(id, stars);
    }
    HapticFeedback.mediumImpact();
    checkAchievements(context);
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_seconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Меморі 🃏')),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text('Ходи: $_moves',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(width: 12),
                    Text('⏱ $mm:$ss',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    const Spacer(),
                    IconButton(
                      tooltip: _sound ? 'Вимкнути звук' : 'Увімкнути звук',
                      icon: Icon(_sound ? Icons.volume_up_rounded : Icons.volume_off_rounded),
                      onPressed: () => setState(() => _sound = !_sound),
                    ),
                    IconButton(
                      tooltip: 'Нова гра',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: _newGame,
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Знайди пари: склад ↔ картинка',
                    style: TextStyle(fontSize: 13)),
              ),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  padding: const EdgeInsets.all(12),
                  childAspectRatio: 0.78,
                  children: [
                    for (var i = 0; i < _cards.length; i++)
                      _MemCardView(
                        key: ValueKey(_cards[i].id),
                        card: _cards[i],
                        onTap: () => _tapCard(i),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_won)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.55),
                child: Center(
                  child: Card(
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    margin: const EdgeInsets.all(32),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 72)),
                          Text('⭐' * _stars, style: const TextStyle(fontSize: 32)),
                          const SizedBox(height: 8),
                          Text('Ходи: $_moves   Час: $mm:$ss',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FilledButton.tonal(
                                onPressed: _newGame,
                                child: const Text('Ще раз'),
                              ),
                              const SizedBox(width: 12),
                              FilledButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('До мапи'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MemCardView extends StatefulWidget {
  const _MemCardView({super.key, required this.card, required this.onTap});
  final _MemCard card;
  final VoidCallback onTap;
  @override
  State<_MemCardView> createState() => _MemCardViewState();
}

class _MemCardViewState extends State<_MemCardView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: (widget.card.flipped || widget.card.matched) ? 1 : 0,
  );

  @override
  void didUpdateWidget(_MemCardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.card.flipped || widget.card.matched;
    if (target && _c.value < 1) {
      _c.forward();
    } else if (!target && _c.value > 0) {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final v = _c.value;
          final face = v > 0.5;
          final angle = face ? (v - 1) * pi : v * pi;
          return GestureDetector(
            onTap: widget.onTap,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angle),
              child: face
                  ? Container(
                      decoration: BoxDecoration(
                        color: widget.card.matched
                            ? AppColors.teal.withValues(alpha: 0.30)
                            : scheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: widget.card.matched
                              ? AppColors.teal
                              : scheme.outlineVariant,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.card.content,
                        style: TextStyle(
                          fontSize: widget.card.isText ? 22 : 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: AppColors.grape,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🦉', style: TextStyle(fontSize: 28)),
                    ),
            ),
          );
        },
      ),
    );
  }
}
