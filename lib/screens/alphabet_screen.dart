import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../alphabet_data.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';

class AlphabetScreen extends StatelessWidget {
  const AlphabetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cols = gridColumns(context, compact: 4, medium: 6, expanded: 8);
    final s = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: const Text('Азбука 🔤')),
      body: AdaptiveWidth(
        maxWidth: 1100,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Chip(
                  label: Text(
                      'Вивчено: ${s.lettersLearned} / ${ukrainianAlphabet.length}',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: ukrainianAlphabet.length,
                itemBuilder: (_, i) => _LetterTile(letter: ukrainianAlphabet[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter});
  final Letter letter;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final learned = s.isLetterLearned(letter.char);
    final paper = AppColors.paperOf(context);
    final ink = AppColors.inkOf(context);
    return GestureDetector(
      onTap: () => _openLetter(context),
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
        child: Text(letter.char,
            style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: ink)),
      ),
    );
  }

  void _openLetter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _LetterSheet(letter: letter),
    );
  }
}

class _LetterSheet extends StatefulWidget {
  const _LetterSheet({required this.letter});
  final Letter letter;
  @override
  State<_LetterSheet> createState() => _LetterSheetState();
}

class _LetterSheetState extends State<_LetterSheet> {
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppSettings>();
    if (!s.isLetterLearned(widget.letter.char)) {
      s.markLetterLearned(widget.letter.char);
    }
  }

  Future<void> _play() async {
    if (_playing) return;
    setState(() => _playing = true);
    await Speech.say(widget.letter.name, rate: 0.4)
        .timeout(const Duration(seconds: 4), onTimeout: () {});
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.letter;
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l.char,
                    style: TextStyle(
                        fontSize: 96, fontWeight: FontWeight.w900, color: ink)),
                const SizedBox(width: 16),
                Text(l.lower,
                    style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        color: ink.withValues(alpha: 0.6))),
              ],
            ),
            const SizedBox(height: 12),
            Text(l.emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(l.rhyme,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, height: 1.4)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _play,
              icon: Icon(_playing ? Icons.hourglass_top : Icons.volume_up_rounded),
              label: Text(_playing ? 'Говорю...' : 'Прослухати «${l.name}»'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
