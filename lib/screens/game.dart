import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../data.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';
import '../widgets.dart';

class _ChipData {
  _ChipData(this.id, this.text);
  final int id;
  final String text;
  bool used = false;
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.words, this.levelId});
  final List<Word>? words;
  final int? levelId;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final _rnd = Random();
  late final AnimationController _shake =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  late final AnimationController _confetti =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  int _level = 1;
  List<Word> _queue = [];
  int _index = 0;
  int _filled = 0;
  int _mistakes = 0;
  int _sessionStars = 0;
  int _roundStars = 0;
  bool _roundDone = false;
  bool _finished = false;
  bool _sound = true;
  int _confettiSeed = 0;
  List<_ChipData> _chips = [];
  int? _shakingId;
  int? _hintId;

  static const _chipColors = [
    AppColors.coral, AppColors.teal, AppColors.grape, AppColors.sky,
  ];

  List<Word> get _all => widget.words ?? words;
  List<int> get _levels => _all.map((w) => w.level).toSet().toList()..sort();
  int get _currentLevel => _levels.contains(_level) ? _level : _levels.first;

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  @override
  void dispose() {
    _shake.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _startSession() {
    _queue = _all.where((w) => w.level == _currentLevel).toList()..shuffle(_rnd);
    _index = 0;
    _sessionStars = 0;
    _finished = false;
    _setupRound();
  }

  void _setupRound() {
    final w = _queue[_index];
    _filled = 0;
    _mistakes = 0;
    _roundDone = false;
    _roundStars = 0;
    _shakingId = null;
    _hintId = null;
    final extras = _currentLevel == 1 ? 0 : (_currentLevel == 2 ? 1 : 2);
    final pool = ['ба', 'ко', 'ма', 'та', 'ро', 'лу', 'ня', 'ся', 'ди', 'во', 'ка', 'ша']
        .where((s) => !w.syllables.contains(s))
        .toList()
      ..shuffle(_rnd);
    final all = [...w.syllables, ...pool.take(extras)]..shuffle(_rnd);
    _chips = [for (var i = 0; i < all.length; i++) _ChipData(i, all[i])];
    setState(() {});
  }

  Future<void> _say(String s) async {
    if (!_sound) return;
    await Speech.say(s, rate: context.read<AppSettings>().speechRate);
  }

  Future<void> _tapChip(_ChipData c) async {
    if (_roundDone || c.used) return;
    final w = _queue[_index];
    if (c.text == w.syllables[_filled]) {
      HapticFeedback.lightImpact();
      setState(() {
        c.used = true;
        _filled++;
        _hintId = null;
      });
      await _say(c.text);
      if (!mounted) return;
      if (_filled == w.syllables.length) _completeRound();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _mistakes++;
        _shakingId = c.id;
      });
      _shake.forward(from: 0);
    }
  }

  void _completeRound() {
    final stars = _mistakes == 0 ? 3 : (_mistakes == 1 ? 2 : 1);
    setState(() {
      _roundDone = true;
      _roundStars = stars;
      _sessionStars += stars;
      _confettiSeed = _rnd.nextInt(1 << 30);
    });
    final s = context.read<AppSettings>();
    s.addWordRead();
    s.addGamePlayed();
    if (stars == 3) s.addPerfectRound();
    final id = widget.levelId;
    if (id != null && stars > s.getLevelStars(id)) {
      s.setLevelStars(id, stars);
    }
    HapticFeedback.mediumImpact();
    _confetti.forward(from: 0);
    _say(_queue[_index].text);
    checkAchievements(context);
  }

  void _next() {
    if (_index + 1 >= _queue.length) {
      setState(() => _finished = true);
    } else {
      setState(() => _index++);
      _setupRound();
    }
  }

  void _hint() {
    final w = _queue[_index];
    final chip = _chips.firstWhere((c) => !c.used && c.text == w.syllables[_filled]);
    setState(() => _hintId = chip.id);
    _say(w.text);
  }

  @override
  Widget build(BuildContext context) {
    final upper = context.watch<AppSettings>().upperCase;
    final scheme = Theme.of(context).colorScheme;
    final w = _queue[_index];
    String show(String s) => upper ? s.toUpperCase() : s;

    Widget slot(int i) {
      final isFilled = i < _filled;
      return TweenAnimationBuilder<double>(
        key: ValueKey('slot_${_index}_${i}_$isFilled'),
        tween: Tween(begin: isFilled ? 0.5 : 1, end: 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          width: 88,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isFilled
                ? AppColors.teal.withValues(alpha: 0.25)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isFilled ? AppColors.teal : scheme.outlineVariant,
              width: 2,
            ),
          ),
          child: Text(
            isFilled ? show(w.syllables[i]) : '•',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isFilled ? scheme.onSurface : scheme.outline,
            ),
          ),
        ),
      );
    }

    Widget chip(_ChipData c) {
      Widget tile = Opacity(
        opacity: c.used ? 0 : 1,
        child: TapTile(
          color: _hintId == c.id ? AppColors.sky : _chipColors[c.id % _chipColors.length],
          onTap: () => _tapChip(c),
          child: Text(show(c.text),
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.ink)),
        ),
      );
      if (_shakingId == c.id) {
        tile = AnimatedBuilder(
          animation: _shake,
          builder: (_, child) => Transform.translate(
            offset: Offset(sin(_shake.value * pi * 4) * 8, 0),
            child: child,
          ),
          child: tile,
        );
      }
      return SizedBox(width: 92, height: 68, child: tile);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Збери слово 🎮')),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(_finished ? 'Фініш!' : 'Слово ${_index + 1}/${_queue.length}',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    const Spacer(),
                    Text('⭐ $_sessionStars',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    IconButton(
                      tooltip: _sound ? 'Вимкнути звук' : 'Увімкнути звук',
                      icon: Icon(_sound ? Icons.volume_up_rounded : Icons.volume_off_rounded),
                      onPressed: () => setState(() => _sound = !_sound),
                    ),
                    IconButton(
                      tooltip: 'Почати спочатку',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: _startSession,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final l in _levels)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(
                            switch (l) { 1 => '1 склад', 2 => '2 склади', _ => '3+ склади' }),
                        selected: _currentLevel == l,
                        onSelected: (_) {
                          setState(() => _level = l);
                          _startSession();
                        },
                      ),
                    ),
                ],
              ),
              Expanded(
                child: _finished
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🏆', style: TextStyle(fontSize: 96)),
                            const SizedBox(height: 12),
                            const Text('Молодець!',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 8),
                            Text('Зібрано слів: ${_queue.length}   ⭐ $_sessionStars',
                                style: const TextStyle(fontSize: 18)),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: _startSession,
                              icon: const Text('🔄'),
                              label: const Text('Грати ще'),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(w.emoji, style: const TextStyle(fontSize: 80)),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [for (var i = 0; i < w.syllables.length; i++) slot(i)],
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [for (final c in _chips) chip(c)],
                          ),
                        ],
                      ),
              ),
              SizedBox(
                height: 76,
                child: Center(
                  child: _finished
                      ? const SizedBox.shrink()
                      : _roundDone
                          ? TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutBack,
                              builder: (_, v, child) =>
                                  Transform.scale(scale: v, child: child),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('⭐' * _roundStars,
                                      style: const TextStyle(fontSize: 28)),
                                  const SizedBox(width: 16),
                                  FilledButton(
                                    onPressed: _next,
                                    child: Text(_index + 1 >= _queue.length
                                        ? 'Фініш 🏆'
                                        : 'Далі ➜'),
                                  ),
                                ],
                              ),
                            )
                          : TextButton.icon(
                              onPressed: _hint,
                              icon: const Text('🔊'),
                              label: const Text('Підказка'),
                            ),
                ),
              ),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confetti,
                builder: (_, __) => CustomPaint(
                  painter: _ConfettiPainter(_confetti.value, _confettiSeed),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.seed);
  final double t;
  final int seed;

  static const _colors = [
    AppColors.coral, AppColors.teal, AppColors.grape, AppColors.sky,
    Color(0xFFFFD43B), Color(0xFFFF6B6B),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rnd = Random(seed);
    final paint = Paint();
    for (var i = 0; i < 60; i++) {
      final x0 = rnd.nextDouble() * size.width;
      final vx = (rnd.nextDouble() - 0.5) * 160;
      final vy = -(120 + rnd.nextDouble() * 220);
      final spin = rnd.nextDouble() * pi * 2;
      final cw = 6 + rnd.nextDouble() * 6;
      final ch = 8 + rnd.nextDouble() * 8;
      final x = x0 + vx * t;
      final y = size.height * 0.35 + vy * t + 420 * t * t;
      if (y > size.height + 20) continue;
      paint.color = _colors[i % _colors.length].withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin + t * 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: cw, height: ch),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t || old.seed != seed;
}
