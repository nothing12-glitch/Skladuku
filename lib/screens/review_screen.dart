import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../data.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../syllables.dart';
import '../theme.dart';
import '../widgets.dart';

/// «Повторювач» — сова дає слова, які дитина вже майже забула.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  List<Word> _queue = const [];
  List<Word> _options = const [];
  int _index = -1;
  int? _picked;
  int _correct = 0;
  bool _answered = false;
  bool _finished = false;
  final Random _rnd = Random();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  void _start() {
    _queue = context.read<AppSettings>().dueReviews();
    _index = -1;
    _finished = _queue.isEmpty;
    _next();
  }

  void _next() {
    if (_index + 1 >= _queue.length) {
      setState(() => _finished = true);
      if (mounted) checkAchievements(context);
      return;
    }
    final pool = context.read<AppSettings>().reviewPool;
    final target = _queue[_index + 1];
    setState(() {
      _index++;
      _answered = false;
      _picked = null;
      _options = _choicesFor(target, pool);
    });
    Speech.say(target.text, rate: context.read<AppSettings>().speechRate);
  }

  /// Три підказки з тієї ж довжини — щоб вуха справді слухали, а не вгадували.
  List<Word> _choicesFor(Word target, List<Word> pool) {
    final same = pool
        .where((w) => w.text != target.text && w.syllables.length == target.syllables.length)
        .toList();
    final rest = pool.where((w) => w.text != target.text).toList();
    same.shuffle(_rnd);
    rest.shuffle(_rnd);
    final distractors = <Word>[];
    for (final w in [...same, ...rest]) {
      if (distractors.length >= 3) break;
      if (distractors.any((d) => d.text == w.text)) continue;
      distractors.add(w);
    }
    return [target, ...distractors]..shuffle(_rnd);
  }

  void _tap(int i) {
    if (_answered) return;
    final s = context.read<AppSettings>();
    final target = _queue[_index];
    final known = _options[i].text == target.text;
    setState(() {
      _answered = true;
      _picked = i;
      if (known) _correct++;
    });
    s.recordReview(target, known: known);
    if (known) {
      Speech.playSuccess();
    } else {
      Speech.playError();
      Speech.say(target.text, rate: s.speechRate);
    }
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _next();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Повторювач 🔁'),
        actions: [
          if (_queue.isNotEmpty && !_finished)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text('${_index + 1} / ${_queue.length}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: _finished ? _summary(s) : _round(s),
        ),
      ),
    );
  }

  Widget _round(AppSettings s) {
    final target = _queue[_index];
    final revealed = _answered;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Text(
          revealed ? target.emoji : '🦉',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 92),
        ),
        const SizedBox(height: 8),
        Text(
          revealed
              ? hyphenated(target.text).toUpperCase()
              : 'Послухай і знайди це слово',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: revealed ? 24 : 16,
              fontWeight: FontWeight.w900,
              color: AppColors.inkOf(context).withValues(alpha: revealed ? 1 : 0.75)),
        ),
        const SizedBox(height: 14),
        Center(
          child: FilledButton.icon(
            onPressed: () => Speech.say(target.text, rate: s.speechRate),
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Скажи ще раз'),
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < _options.length; i++) ...[
          _OptionTile(
            label: _showSyllables(s, _options[i]),
            state: revealed
                ? _options[i].text == target.text
                    ? _OptionState.right
                    : i == _picked
                        ? _OptionState.wrong
                        : _OptionState.dim
                : _OptionState.idle,
            onTap: () => _tap(i),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  String _showSyllables(AppSettings s, Word w) =>
      s.upperCase ? hyphenated(w.text).toUpperCase() : hyphenated(w.text);

  Widget _summary(AppSettings s) {
    final done = _correct;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
      children: [
        Text(_queue.isEmpty ? '🌱' : '🔁',
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 84)),
        const SizedBox(height: 10),
        Text(
          _queue.isEmpty ? 'На сьогодні все повторено!' : 'Сеанс завершено!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          _queue.isEmpty
              ? 'Сова покладе у чергу нові слова завтра — або просто зайди пізніше.'
              : 'Правильних відповідей: $done із ${_queue.length}. '
                  'У базі вже ${s.matureWords} міцних слів.',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 15, color: AppColors.inkOf(context).withValues(alpha: 0.8)),
        ),
        const SizedBox(height: 22),
        if (s.dueReviewCount > 0)
          FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Ще одне коло'),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.check_rounded),
          label: const Text('Готово'),
        ),
      ],
    );
  }
}

enum _OptionState { idle, right, wrong, dim }

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.state, required this.onTap});
  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.right => AppColors.teal,
      _OptionState.wrong => AppColors.coral,
      _OptionState.dim => AppColors.grape.withValues(alpha: 0.35),
      _OptionState.idle => AppColors.grape,
    };
    return SizedBox(
      height: 68,
      child: TapTile(
        color: color,
        onTap: state == _OptionState.idle ? onTap : () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Text(
                switch (state) {
                  _OptionState.right => '✅',
                  _OptionState.wrong => '🙈',
                  _ => '🔤',
                },
                style: const TextStyle(fontSize: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
