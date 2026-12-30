import 'dart:async';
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

/// «Що зникло?» — картики лежать перед дитиною, одна ховається.
/// Тренує зорову пам'ять разом зі словом.
class MissingScreen extends StatefulWidget {
  const MissingScreen({super.key});

  @override
  State<MissingScreen> createState() => _MissingScreenState();
}

class _MissingScreenState extends State<MissingScreen> {
  static const _rounds = 8;

  final Random _rnd = Random();
  List<Word> _pool = const [];
  List<Word> _set = const [];
  List<Word> _options = const [];
  Word? _missing;
  int _round = 0;
  int _correct = 0;
  bool _asking = false;
  bool _answered = false;
  bool _finished = false;
  int? _picked;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pool = context.read<AppSettings>().reviewPool
        .where((w) => w.emoji.isNotEmpty && w.emoji != '🔤')
        .toList(growable: false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startRound());
  }

  @override
  void dispose() {
    _timer?.cancel();
    Speech.stop();
    super.dispose();
  }

  int _setSize() => 3 + (_round >= 3 ? 1 : 0) + (_round >= 6 ? 1 : 0);

  Future<void> _startRound() async {
    if (_round >= _rounds || _pool.length < 4) {
      setState(() => _finished = true);
      if (mounted) checkAchievements(context);
      return;
    }
    final shuffled = [..._pool]..shuffle(_rnd);
    final size = min(_setSize(), shuffled.length - 1);
    final set = shuffled.sublist(0, size + 1);
    final hidden = set[_rnd.nextInt(set.length)];
    final others = shuffled
        .where((w) => !set.any((s) => s.text == w.text) && w.emoji != '🔤')
        .take(3)
        .toList();
    setState(() {
      _set = set;
      _missing = hidden;
      _options = [hidden, ...others]..shuffle(_rnd);
      _asking = false;
      _answered = false;
      _picked = null;
    });
    for (final w in set) {
      await Speech.say(w.text, rate: context.read<AppSettings>().speechRate);
      if (!mounted) return;
    }
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _asking = true);
      Speech.say('Ой! А що зникло?', rate: context.read<AppSettings>().speechRate);
    });
  }

  void _tap(int i) {
    if (_answered) return;
    final s = context.read<AppSettings>();
    final hit = _options[i].text == _missing?.text;
    setState(() {
      _answered = true;
      _picked = i;
      if (hit) {
        _correct++;
        s.addMissingWin();
      }
    });
    if (hit) {
      Speech.playSuccess();
    } else {
      Speech.playError();
    }
    Speech.say(_missing?.text ?? '', rate: s.speechRate);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      _round++;
      _startRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Що зникло? 👀'),
        actions: [
          if (!_finished)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text('${_round + 1} / $_rounds',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 820,
          child: _pool.length < 4
              ? _emptyPool()
              : _finished
                  ? _summary(s)
                  : _roundView(),
        ),
      ),
    );
  }

  Widget _emptyPool() => const Padding(
        padding: EdgeInsets.all(28),
        child: Text('Словник ще замалий для гри. Прочитай кілька слів!',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
      );

  Widget _roundView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Text(
          _asking ? 'Одне слово сховалось. Знайди його!' : 'Запам\'ятай картики 👇',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final w in _set)
              if (_asking && w.text == _missing?.text)
                _hiddenCard()
              else
                _emojiCard(w),
          ],
        ),
        if (_asking) ...[
          const SizedBox(height: 22),
          Text('Якого слова не стало?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.inkOf(context).withValues(alpha: 0.75))),
          const SizedBox(height: 12),
          for (var i = 0; i < _options.length; i++) ...[
            _OptionCard(
              word: _options[i],
              state: _answered
                  ? _options[i].text == _missing?.text
                      ? _OptionMark.right
                      : i == _picked
                          ? _OptionMark.wrong
                          : _OptionMark.dim
                  : _OptionMark.idle,
              onTap: () => _tap(i),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }

  Widget _emojiCard(Word w) => SizedBox(
        width: 116,
        height: 116,
        child: TapTile(
          color: AppColors.sky,
          onTap: () => Speech.say(w.text, rate: context.read<AppSettings>().speechRate),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(w.emoji, style: const TextStyle(fontSize: 46)),
              const SizedBox(height: 6),
              Text(hyphenated(w.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
            ],
          ),
        ),
      );

  Widget _hiddenCard() => SizedBox(
        width: 116,
        height: 116,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.ink.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.coral.withValues(alpha: 0.5), width: 2),
          ),
          child: const Text('❓', style: TextStyle(fontSize: 40)),
        ),
      );

  Widget _summary(AppSettings s) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
        children: [
          Text(_correct >= 6 ? '🏆' : '👀',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 84)),
          const SizedBox(height: 10),
          Text('Влучних відповідей: $_correct із $_rounds',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('Усього виграно раундів: ${s.missingWins}',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15, color: AppColors.inkOf(context).withValues(alpha: 0.8))),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () {
              setState(() {
                _round = 0;
                _correct = 0;
                _finished = false;
              });
              _startRound();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Грати ще'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Домовили'),
          ),
        ],
      );
}

enum _OptionMark { idle, right, wrong, dim }

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.word, required this.state, required this.onTap});
  final Word word;
  final _OptionMark state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionMark.right => AppColors.teal,
      _OptionMark.wrong => AppColors.coral,
      _OptionMark.dim => AppColors.sky.withValues(alpha: 0.35),
      _OptionMark.idle => AppColors.sky,
    };
    return SizedBox(
      height: 74,
      child: TapTile(
        color: color,
        onTap: state == _OptionMark.idle ? onTap : () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Text(word.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(hyphenated(word.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
