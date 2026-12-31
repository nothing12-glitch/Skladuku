import 'package:flutter/material.dart';

import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class _KWord {
  const _KWord(this.word, this.emoji, this.syllables);
  final String word;
  final String emoji;
  final List<String> syllables;
}

const _words = <_KWord>[
  _KWord('мама', '👩', ['ма', 'ма']),
  _KWord('тато', '👨', ['та', 'то']),
  _KWord('баба', '👵', ['ба', 'ба']),
  _KWord('лисиця', '🦊', ['ли', 'си', 'ця']),
  _KWord('ведмідь', '🐻', ['вед', 'мідь']),
  _KWord('зайчик', '🐰', ['зай', 'чик']),
  _KWord('бджола', '🐝', ['бджо', 'ла']),
  _KWord('малина', '🍇', ['ма', 'ли', 'на']),
  _KWord('сонце', '☀️', ['сон', 'це']),
  _KWord('місяць', '🌙', ['мі', 'сяць']),
  _KWord('квітка', '🌸', ['квіт', 'ка']),
  _KWord('гарбуз', '🎃', ['гар', 'буз']),
];

class KaraokeScreen extends StatefulWidget {
  const KaraokeScreen({super.key});
  @override
  State<KaraokeScreen> createState() => _KaraokeScreenState();
}

class _KaraokeScreenState extends State<KaraokeScreen> {
  int _index = 0;
  int _active = -1;
  bool _whole = false;
  bool _busy = false;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  Future<void> _play() async {
    if (_busy) return;
    setState(() => _busy = true);
    final w = _words[_index];
    final speaking = Speech.say(w.word, rate: 0.4);
    final step = Speech.estimateMs(w.word, 0.4) ~/ w.syllables.length;
    await Future<void>.delayed(const Duration(milliseconds: 260));
    for (var i = 0; i < w.syllables.length; i++) {
      if (!mounted) return;
      setState(() {
        _active = i;
        _whole = false;
      });
      await Future<void>.delayed(Duration(milliseconds: step));
    }
    if (!mounted) return;
    setState(() {
      _active = -1;
      _whole = true;
    });
    await speaking;
    if (!mounted) return;
    setState(() => _busy = false);
  }

  void _go(int d) {
    Speech.stop();
    setState(() {
      _index = (_index + d) % _words.length;
      if (_index < 0) _index += _words.length;
      _active = -1;
      _whole = false;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final w = _words[_index];
    return Scaffold(
      appBar: AppBar(title: const Text('Караоке-слова 🎤')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Chip(label: Text('${_index + 1} / ${_words.length}')),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      key: ValueKey(_index),
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.sky.withValues(alpha: 0.18),
                            AppColors.grape.withValues(alpha: 0.12),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _whole ? AppColors.teal : AppColors.sky.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(w.emoji, style: const TextStyle(fontSize: 72)),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [
                              for (var i = 0; i < w.syllables.length; i++)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _active == i
                                        ? AppColors.coral
                                        : (_whole ? AppColors.teal.withValues(alpha: 0.2) : AppColors.paperOf(context)),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: _active == i ? AppColors.coral : ink.withValues(alpha: 0.15),
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    w.syllables[i],
                                    style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: _active == i ? Colors.white : ink,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _whole ? 'Разом: ${w.word}!' : 'Читай по складах разом із голосом',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _whole ? AppColors.teal : ink.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Попереднє',
                      icon: const Icon(Icons.skip_previous_rounded, size: 34),
                      onPressed: _busy ? null : () => _go(-1),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _busy ? null : _play,
                      icon: _busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.play_arrow_rounded),
                      label: Text(_busy ? 'Читаю…' : 'Читати по складах'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Наступне',
                      icon: const Icon(Icons.skip_next_rounded, size: 34),
                      onPressed: _busy ? null : () => _go(1),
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
