import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../math_data.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';

class MathScreen extends StatelessWidget {
  const MathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final wide = screenSizeOf(context) != ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(title: const Text('Лічба 🔢')),
      body: AdaptiveWidth(
        maxWidth: 800,
        child: Padding(
          padding: EdgeInsets.all(wide ? 32 : 20),
          child: Column(
            children: [
              Center(
                child: Chip(
                  label: Text(
                      'Вивчено цифр: ${s.numbersLearned} / ${mathNumbers.length}',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    _MathSection(
                      emoji: '🔢',
                      title: 'Цифри',
                      subtitle: 'Вивчи цифри від 0 до 10',
                      color: AppColors.coral,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const NumbersScreen())),
                    ),
                    const SizedBox(height: 12),
                    _MathSection(
                      emoji: '🎯',
                      title: 'Порахуй',
                      subtitle: 'Скільки предметів на екрані?',
                      color: AppColors.teal,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CountingGame())),
                    ),
                    const SizedBox(height: 12),
                    _MathSection(
                      emoji: '➕',
                      title: 'Приклади',
                      subtitle: 'Просте додавання',
                      color: AppColors.grape,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AdditionGame())),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MathSection extends StatelessWidget {
  const _MathSection({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final String emoji, title, subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.9))),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class NumbersScreen extends StatelessWidget {
  const NumbersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cols = gridColumns(context, compact: 3, medium: 4, expanded: 5);
    final s = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: const Text('Цифри 🔢')),
      body: AdaptiveWidth(
        maxWidth: 800,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Chip(
                  label: Text(
                      'Вивчено: ${s.numbersLearned} / ${mathNumbers.length}',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: mathNumbers.length,
                itemBuilder: (_, i) => _NumberTile(number: mathNumbers[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.number});
  final MathNumber number;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final learned = s.isNumberLearned(number.digit);
    final paper = AppColors.paperOf(context);
    final ink = AppColors.inkOf(context);
    return GestureDetector(
      onTap: () => _openNumber(context),
      child: Container(
        decoration: BoxDecoration(
          color: learned ? AppColors.teal.withValues(alpha: 0.20) : paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: learned ? AppColors.teal : ink.withValues(alpha: 0.15),
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${number.digit}',
                style: TextStyle(
                    fontSize: 40, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 4),
            Text(number.emoji, style: const TextStyle(fontSize: 24)),
          ],
        ),
      ),
    );
  }

  void _openNumber(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _NumberSheet(number: number),
    );
  }
}

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({required this.number});
  final MathNumber number;
  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppSettings>();
    if (!s.isNumberLearned(widget.number.digit)) {
      s.markNumberLearned(widget.number.digit);
    }
  }

  Future<void> _play() async {
    if (_playing) return;
    setState(() => _playing = true);
    await Speech.say(widget.number.name, rate: 0.4)
        .timeout(const Duration(seconds: 4), onTimeout: () {});
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.number;
    final ink = AppColors.inkOf(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 20),
            Text('${n.digit}',
                style: TextStyle(
                    fontSize: 120, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 12),
            Text(n.emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(n.rhyme,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, height: 1.4)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _play,
              icon: Icon(_playing ? Icons.hourglass_top : Icons.volume_up_rounded),
              label: Text(_playing ? 'Говорю...' : 'Прослухати «${n.name}»'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class CountingGame extends StatefulWidget {
  const CountingGame({super.key});
  @override
  State<CountingGame> createState() => _CountingGameState();
}

class _CountingGameState extends State<CountingGame> {
  final _rnd = Random();
  late CountingProblem _problem;
  late List<int> _options;
  int? _selectedAnswer;
  bool _correct = false;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _newProblem();
  }

  void _newProblem() {
    final problem = countingProblems[_rnd.nextInt(countingProblems.length)];
    final opts = <int>{problem.count};
    while (opts.length < 6) {
      opts.add(_rnd.nextInt(11));
    }
    final list = opts.toList()..shuffle(_rnd);
    setState(() {
      _problem = problem;
      _options = list;
      _selectedAnswer = null;
      _correct = false;
      _showResult = false;
    });
  }

  void _checkAnswer(int answer) {
    setState(() {
      _selectedAnswer = answer;
      _showResult = true;
      _correct = answer == _problem.count;
    });
    if (_correct) {
      context.read<AppSettings>().addCountingWin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Порахуй 🎯')),
      body: AdaptiveWidth(
        maxWidth: 600,
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Скільки тут ${_problem.emoji}?',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 32),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (var i = 0; i < _problem.count; i++)
                          Text(_problem.emoji,
                              style: const TextStyle(fontSize: 48)),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final a in _options)
                          _AnswerButton(
                            answer: a,
                            selected: _selectedAnswer == a,
                            correct: _showResult && a == _problem.count,
                            wrong: _showResult &&
                                _selectedAnswer == a &&
                                a != _problem.count,
                            onTap: _showResult ? null : () => _checkAnswer(a),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_showResult)
                      Column(
                        children: [
                          Text(
                            _correct ? '✅ Правильно!' : '❌ Неправильно',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color:
                                    _correct ? AppColors.teal : AppColors.coral),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _newProblem,
                            icon: const Text('🔄'),
                            label: const Text('Наступне'),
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
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.answer,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });
  final int answer;
  final bool selected, correct, wrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color color;
    if (correct) {
      color = AppColors.teal;
    } else if (wrong) {
      color = AppColors.coral;
    } else if (selected) {
      color = AppColors.grape;
    } else {
      color = AppColors.sky;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text('$answer',
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
      ),
    );
  }
}

class AdditionGame extends StatefulWidget {
  const AdditionGame({super.key});
  @override
  State<AdditionGame> createState() => _AdditionGameState();
}

class _AdditionGameState extends State<AdditionGame> {
  final _rnd = Random();
  late MathProblem _problem;
  late List<int> _options;
  int? _selectedAnswer;
  bool _correct = false;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _newProblem();
  }

  void _newProblem() {
    final problem = mathProblems[_rnd.nextInt(mathProblems.length)];
    final opts = <int>{problem.answer};
    if (problem.answer + 1 <= 12) opts.add(problem.answer + 1);
    if (problem.answer - 1 >= 0) opts.add(problem.answer - 1);
    while (opts.length < 3) {
      opts.add(_rnd.nextInt(12));
    }
    final list = opts.toList()..shuffle(_rnd);
    setState(() {
      _problem = problem;
      _options = list;
      _selectedAnswer = null;
      _correct = false;
      _showResult = false;
    });
  }

  void _checkAnswer(int answer) {
    setState(() {
      _selectedAnswer = answer;
      _showResult = true;
      _correct = answer == _problem.answer;
    });
    if (_correct) {
      context.read<AppSettings>().addAdditionWin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Приклади ➕')),
      body: AdaptiveWidth(
        maxWidth: 600,
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Скільки буде?',
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 32),
                    Text('${_problem.a} + ${_problem.b} = ?',
                        style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: AppColors.inkOf(context))),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final a in _options)
                          _AnswerButton(
                            answer: a,
                            selected: _selectedAnswer == a,
                            correct: _showResult && a == _problem.answer,
                            wrong: _showResult &&
                                _selectedAnswer == a &&
                                a != _problem.answer,
                            onTap: _showResult ? null : () => _checkAnswer(a),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_showResult)
                      Column(
                        children: [
                          Text(
                            _correct ? '✅ Правильно!' : '❌ Неправильно',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color:
                                    _correct ? AppColors.teal : AppColors.coral),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _newProblem,
                            icon: const Text('🔄'),
                            label: const Text('Наступний приклад'),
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
    );
  }
}
