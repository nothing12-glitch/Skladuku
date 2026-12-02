import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../stories_data.dart';
import '../theme.dart';

class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cols = gridColumns(context, compact: 1, medium: 2, expanded: 3);

    return Scaffold(
      appBar: AppBar(title: const Text('Казки 📚')),
      body: AdaptiveWidth(
        maxWidth: 1000,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Chip(
                  label: Text(
                      'Прочитано: ${s.storiesRead} / ${stories.length}',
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
                  childAspectRatio:
                      screenSizeOf(context) != ScreenSize.compact ? 1.8 : 1.4,
                ),
                itemCount: stories.length,
                itemBuilder: (_, i) => _StoryCard(story: stories[i]),
              ),
            ),
          ],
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
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StoryReader(story: story)),
      ),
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
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900, color: ink)),
            if (read)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('✅ Прочитано',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teal)),
              ),
          ],
        ),
      ),
    );
  }
}

class StoryReader extends StatefulWidget {
  const StoryReader({super.key, required this.story});
  final Story story;
  @override
  State<StoryReader> createState() => _StoryReaderState();
}

class _StoryReaderState extends State<StoryReader> {
  int _currentWord = -1;
  bool _playing = false;
  bool _stopped = false;
  bool _finished = false;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  Future<void> _playAll() async {
    if (_playing) return;
    setState(() {
      _playing = true;
      _finished = false;
      _stopped = false;
      _currentWord = -1;
    });
    final words = widget.story.words;
    for (var i = 0; i < words.length; i++) {
      if (!mounted || _stopped) return;
      setState(() => _currentWord = i);
      // timeout захищає від зависання TTS на вебі
      await Speech.say(words[i], rate: 0.35)
          .timeout(const Duration(seconds: 4), onTimeout: () {});
      if (!mounted || _stopped) return;
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (!mounted) return;
    setState(() {
      _playing = false;
      _finished = true;
      _currentWord = -1;
    });
    // Зараховуємо ТІЛЬКИ після повного прочитання
    final s = context.read<AppSettings>();
    if (!s.isStoryRead(widget.story.id)) {
      s.markStoryRead(widget.story.id);
    }
    checkAchievements(context);
  }

  void _stop() {
    Speech.stop();
    setState(() {
      _playing = false;
      _stopped = true;
      _currentWord = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.story.words;
    final ink = AppColors.inkOf(context);

    return Scaffold(
      appBar:
          AppBar(title: Text('${widget.story.emoji} ${widget.story.title}')),
      body: AdaptiveWidth(
        maxWidth: 700,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < words.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _currentWord == i
                            ? AppColors.coral.withValues(alpha: 0.3)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        words[i],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: _currentWord == i
                              ? FontWeight.w900
                              : FontWeight.w600,
                          color: _currentWord == i ? AppColors.coral : ink,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_playing)
                    FilledButton.icon(
                      onPressed: _playAll,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Читати вголос'),
                    )
                  else
                    FilledButton.tonalIcon(
                      onPressed: _stop,
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('Зупинити'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _finished
                      ? '🎉 Казку прочитано!'
                      : 'Прослухай казку до кінця, щоб вона зарахувалась 🎧',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: _finished ? AppColors.teal : ink.withValues(alpha: 0.6)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
