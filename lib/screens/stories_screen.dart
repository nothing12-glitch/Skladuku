import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../stories_data.dart';
import '../theme.dart';
import 'voice_screen.dart';

class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cols = gridColumns(context, compact: 1, medium: 2, expanded: 3);

    return Scaffold(
      appBar: AppBar(title: const Text('Казки 📚')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 1000,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: Chip(
                    label: Text('Прочитано: ${s.storiesRead} / ${stories.length}',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: screenSizeOf(context) != ScreenSize.compact ? 1.8 : 1.4,
                  ),
                  itemCount: stories.length,
                  itemBuilder: (_, i) => _StoryCard(story: stories[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story});
  final Story story;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final read = s.isStoryRead(story.id);
    final ink = AppColors.inkOf(context);
    final paper = AppColors.paperOf(context);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StoryReader(story: story))),
      child: Container(
        decoration: BoxDecoration(
          color: read ? AppColors.teal.withValues(alpha: 0.15) : paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: read ? AppColors.teal : ink.withValues(alpha: 0.15),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(story.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(story.title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink)),
            if (read)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('✅ Прочитано',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.teal)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Sentence {
  _Sentence(this.text, this.start, this.end, this.words);
  final String text;
  final int start;
  final int end;
  final List<String> words;
}

class StoryReader extends StatefulWidget {
  const StoryReader({super.key, required this.story});
  final Story story;
  @override
  State<StoryReader> createState() => _StoryReaderState();
}

class _StoryReaderState extends State<StoryReader> {
  final List<_Sentence> _sentences = [];
  int _totalWords = 0;
  int _current = -1;
  bool _playing = false;
  bool _stopped = false;
  bool _finished = false;
  double _rate = 0.42;
  Timer? _highlight;

  @override
  void initState() {
    super.initState();
    var offset = 0;
    for (final m in RegExp(r'[^.!?…]+[.!?…]*').allMatches(widget.story.text)) {
      final s = m.group(0)!.trim();
      if (s.isEmpty) continue;
      final words = s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
      if (words.isEmpty) continue;
      _sentences.add(_Sentence(s, offset, offset + words.length - 1, words));
      offset += words.length;
    }
    _totalWords = offset;
    _rate = Speech.rate.value;
  }

  @override
  void dispose() {
    _highlight?.cancel();
    Speech.stop();
    super.dispose();
  }

  int _wordMs(String w, double r) {
    final factor = (0.5 / r).clamp(0.6, 2.4);
    return ((w.length * 95 + 140) * factor).round();
  }

  Future<void> _play() async {
    if (_playing) return;
    setState(() {
      _playing = true;
      _finished = false;
      _stopped = false;
      _current = -1;
    });
    for (final s in _sentences) {
      if (!mounted || _stopped) return;
      final fut = Speech.say(s.text, rate: _rate);
      var idx = 0;
      void step() {
        if (!mounted || _stopped) return;
        setState(() => _current = s.start + idx);
        idx++;
        if (idx < s.words.length) {
          _highlight = Timer(Duration(milliseconds: _wordMs(s.words[idx - 1], _rate)), step);
        }
      }

      step();
      await fut;
      _highlight?.cancel();
      if (!mounted || _stopped) return;
      setState(() => _current = s.end);
      await Future<void>.delayed(const Duration(milliseconds: 240));
    }
    if (!mounted) return;
    setState(() {
      _playing = false;
      _finished = true;
      _current = -1;
    });
    final st = context.read<AppSettings>();
    if (!st.isStoryRead(widget.story.id)) st.markStoryRead(widget.story.id);
    checkAchievements(context);
  }

  void _stop() {
    _stopped = true;
    _highlight?.cancel();
    Speech.stop();
    setState(() {
      _playing = false;
      _current = -1;
    });
  }

  Widget _textPane(Color ink) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in _sentences) ...[
            Wrap(
              spacing: 6,
              runSpacing: 8,
              children: [
                for (var i = 0; i < s.words.length; i++)
                  GestureDetector(
                    onTap: _playing ? null : () => Speech.say(s.words[i], rate: _rate),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _current == s.start + i
                            ? AppColors.coral.withValues(alpha: 0.3)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        s.words[i],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: _current == s.start + i ? FontWeight.w900 : FontWeight.w600,
                          color: _current == s.start + i ? AppColors.coral : ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _controls(Color ink, {required bool vertical}) {
    final progress = _totalWords == 0 ? 0.0 : ((_current + 1).clamp(0, _totalWords)) / _totalWords;
    final children = <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: _playing ? progress : (_finished ? 1 : 0),
          minHeight: 8,
          backgroundColor: ink.withValues(alpha: 0.12),
          color: AppColors.teal,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!_playing)
            FilledButton.icon(
              onPressed: _play,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Читати вголос'),
            )
          else
            FilledButton.tonalIcon(
              onPressed: _stop,
              icon: const Icon(Icons.stop_rounded),
              label: const Text('Зупинити'),
            ),
          const SizedBox(width: 8),
          ValueListenableBuilder<bool>(
            valueListenable: Speech.muted,
            builder: (context, muted, _) => IconButton(
              tooltip: muted ? 'Увімкнути звук' : 'Вимкнути звук',
              icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
              onPressed: () => Speech.setMuted(!muted),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Темп:', style: TextStyle(fontWeight: FontWeight.w700, color: ink)),
          const SizedBox(width: 8),
          DropdownButton<double>(
            value: _rate,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(value: 0.3, child: Text('Повільно')),
              DropdownMenuItem(value: 0.42, child: Text('Нормально')),
              DropdownMenuItem(value: 0.55, child: Text('Швидко')),
            ],
            onChanged: (v) => setState(() => _rate = v ?? 0.42),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceScreen())),
            icon: const Icon(Icons.record_voice_over_rounded, size: 18),
            label: const Text('Голос'),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        _finished
            ? '🎉 Казку прочитано!'
            : 'Прослухай казку до кінця, щоб вона зарахувалась 🎧',
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: _finished ? AppColors.teal : ink.withValues(alpha: 0.6)),
      ),
    ];
    if (vertical) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.paperOf(context),
          border: Border(top: BorderSide(color: ink.withValues(alpha: 0.1))),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.paperOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ink.withValues(alpha: 0.1)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final wide = screenSizeOf(context) != ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.story.emoji} ${widget.story.title}')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 980,
          child: wide
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _textPane(ink)),
                      const SizedBox(width: 16),
                      SizedBox(width: 320, child: _controls(ink, vertical: false)),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(child: _textPane(ink)),
                    _controls(ink, vertical: true),
                  ],
                ),
        ),
      ),
    );
  }
}
