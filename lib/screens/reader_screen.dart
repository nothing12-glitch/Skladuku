import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../reader_data.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../syllables.dart';
import '../theme.dart';
import '../widgets.dart';

/// Читалка: вибір рівня та тексту.
class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cols = gridColumns(context, compact: 2, medium: 3, expanded: 4);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Читалка 📖'),
        actions: [
          if (s.wpmBest > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  label: Text('⚡ ${s.wpmBest.round()} сл./хв'),
                ),
              ),
            ),
        ],
      ),
      body: AdaptiveWidth(
        maxWidth: 1000,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.sky.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Text('📚', style: TextStyle(fontSize: 34)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Прочитано ${s.textsRead} із $readerTextCount текстів · '
                      '$readerWordTotal слів і $readerSentenceTotal речень',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            for (final level in readerLevels) ...[
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 10),
                child: Row(
                  children: [
                    Text('${level.id}',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(level.color))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(level.name,
                              style: const TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w900)),
                          Text(level.subtitle,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.inkOf(context).withValues(alpha: 0.7))),
                        ],
                      ),
                    ),
                    Text('${textsOfLevel(level.id).where((t) => s.isTextRead(t.id)).length}'
                        '/${textsOfLevel(level.id).length}'),
                  ],
                ),
              ),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.86,
                children: [
                  for (final t in textsOfLevel(level.id))
                    TapTile(
                      color: Color(level.color),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ReaderTextScreen(text: t))),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(t.emoji, style: const TextStyle(fontSize: 36)),
                            const SizedBox(height: 8),
                            Text(t.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white)),
                            const SizedBox(height: 6),
                            Text('${t.wordCount} сл.',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.9))),
                            if (s.isTextRead(t.id))
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text('⭐', style: TextStyle(fontSize: 15)),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Читання одного тексту: склади, озвучка, темп і питання на розуміння.
class ReaderTextScreen extends StatefulWidget {
  const ReaderTextScreen({super.key, required this.text});
  final ReaderText text;

  @override
  State<ReaderTextScreen> createState() => _ReaderTextScreenState();
}

class _ReaderTextScreenState extends State<ReaderTextScreen> {
  final _stopwatch = Stopwatch();
  bool _asSyllables = false;
  int _current = -1;
  int _picked = -1;
  bool _finished = false;
  bool _answered = false;
  double _wpm = 0;

  ReaderText get t => widget.text;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  void _sayWord(String word) {
    if (!_stopwatch.isRunning) _stopwatch.start();
    final clean = word.replaceAll(RegExp(r"[^а-яіїєґА-ЯІЇЄҐ'’]"), '');
    if (clean.isEmpty) return;
    final s = context.read<AppSettings>();
    s.markWordKnown(clean.toLowerCase());
    Speech.say(clean, rate: s.speechRate);
  }

  Future<void> _readAloud() async {
    if (!_stopwatch.isRunning) _stopwatch.start();
    final s = context.read<AppSettings>();
    for (var i = 0; i < t.sentences.length; i++) {
      if (!mounted) return;
      setState(() => _current = i);
      await Speech.say(t.sentences[i], rate: s.speechRate);
    }
    if (!mounted) return;
    setState(() => _current = -1);
  }

  void _finish() {
    if (_finished) return;
    if (!_stopwatch.isRunning) _stopwatch.start();
    _stopwatch.stop();
    final minutes = _stopwatch.elapsed.inSeconds / 60;
    final wpm = minutes <= 0.05 ? 0.0 : t.wordCount / minutes;
    final s = context.read<AppSettings>();
    if (wpm > 0 && wpm < 400) s.submitWpm(wpm);
    s.markTextRead(t.id);
    setState(() {
      _finished = true;
      _wpm = wpm;
    });
    checkAchievements(context);
  }

  void _answer(int i) {
    if (_answered) return;
    final ok = i == t.correct;
    setState(() {
      _picked = i;
      _answered = ok;
    });
    Speech.say(ok ? 'Правильно! Ти справжній читака.' : 'Спробуй ще раз, перечитай уважно.');
    if (ok) checkAchievements(context);
  }

  Widget _wordChip(String raw) {
    final m = RegExp("^([^\\s]*?)([а-яіїєґА-ЯІЇЄҐ'’]+)([^\\s]*)\$").firstMatch(raw);
    final core = m?.group(2) ?? raw;
    final shown = _asSyllables && m != null
        ? '${m.group(1)}${hyphenated(core)}${m.group(3)}'
        : raw;
    return GestureDetector(
      onTap: () => _sayWord(raw),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: Text(shown,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('${t.emoji} ${t.title}'),
        actions: [
          IconButton(
            tooltip: _asSyllables ? 'Звичайний текст' : 'Показати склади',
            icon: Icon(_asSyllables ? Icons.text_fields_rounded : Icons.horizontal_split_rounded),
            onPressed: () => setState(() => _asSyllables = !_asSyllables),
          ),
        ],
      ),
      body: AdaptiveWidth(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _readAloud,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Слухай текст'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _finished ? null : _finish,
                    icon: const Icon(Icons.done_all_rounded),
                    label: Text(_finished ? 'Прочитано ⭐' : 'Я прочитав!'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Топни на будь-яке слово — сова його скаже.',
              style: TextStyle(fontSize: 13, color: ink.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < t.sentences.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: _current == i
                      ? AppColors.coral.withValues(alpha: 0.16)
                      : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _current == i ? AppColors.coral : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Wrap(
                  spacing: 2,
                  runSpacing: 2,
                  children: [
                    for (final w in t.sentences[i].split(' ')) _wordChip(w),
                  ],
                ),
              ),
            if (_finished) _result(context),
            const SizedBox(height: 14),
            _next(context),
          ],
        ),
      ),
    );
  }

  Widget _result(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('⭐ Текст прочитано за ${_stopwatch.elapsed.inSeconds} с',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          if (_wpm > 1) ...[
            const SizedBox(height: 4),
            Text('Темп читання: ${_wpm.round()} слів за хвилину',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 14),
          Text(t.question,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < t.answers.length; i++)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _picked == i
                        ? (i == t.correct ? AppColors.teal : AppColors.coral)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    foregroundColor: _picked == i ? Colors.white : null,
                  ),
                  onPressed: _answered ? null : () => _answer(i),
                  child: Text(t.answers[i]),
                ),
            ],
          ),
          if (_answered)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('🎉 Молодець! Ти зрозумів, що прочитав.',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.teal)),
            ),
        ],
      ),
    );
  }

  Widget _next(BuildContext context) {
    final idx = readerTexts.indexWhere((e) => e.id == t.id);
    if (idx < 0 || idx + 1 >= readerTexts.length) return const SizedBox.shrink();
    final next = readerTexts[idx + 1];
    return Align(
      alignment: Alignment.centerRight,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => ReaderTextScreen(text: next))),
        icon: const Icon(Icons.skip_next_rounded),
        label: Text('Далі: ${next.emoji} ${next.title}'),
      ),
    );
  }
}
