import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../alphabet_data.dart';
import '../math_data.dart';
import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class TracingScreen extends StatefulWidget {
  const TracingScreen({super.key});
  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> {
  int _tab = 0;
  int _idx = 0;
  final List<List<Offset>> _strokes = [];
  List<Offset> _current = [];
  bool _guide = true;
  bool _checking = false;
  String? _result;
  int _stars = 0;

  int get _count => _tab == 0 ? ukrainianAlphabet.length : mathNumbers.length;
  String get _glyph => _tab == 0 ? ukrainianAlphabet[_idx].char : '${mathNumbers[_idx].digit}';
  String get _name => _tab == 0 ? ukrainianAlphabet[_idx].name : mathNumbers[_idx].name;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  void _select(int tab, int idx) {
    Speech.stop();
    setState(() {
      _tab = tab;
      _idx = idx;
      _strokes.clear();
      _current = [];
      _result = null;
      _stars = 0;
    });
    Speech.say(_name);
  }

  void _next() {
    _select(_tab, (_idx + 1) % _count);
  }

  Future<void> _check(double side) async {
    if (_checking || _strokes.isEmpty) return;
    setState(() => _checking = true);
    int stars = 0;
    String msg;
    try {
      final bytes = await _glyphBytes(side);
      if (bytes == null) {
        final pts = _strokes.expand((s) => s).length;
        stars = pts > 40 ? 2 : 1;
        msg = stars >= 2 ? 'Гарно! $_name вийшла.' : 'Ще трішки — і буде ідеально.';
      } else {
        const n = 18;
        final cell = side / n;
        final glyph = <int>{};
        for (var by = 0; by < n; by++) {
          for (var bx = 0; bx < n; bx++) {
            final x = ((bx + 0.5) * cell).floor().clamp(0, side.toInt() - 1);
            final y = ((by + 0.5) * cell).floor().clamp(0, side.toInt() - 1);
            if (bytes[(y * side.toInt() + x) * 4 + 3] > 40) glyph.add(by * n + bx);
          }
        }
        final hit = <int>{};
        var onGlyph = 0;
        var sampled = 0;
        final rad = (side * 0.05 / cell).ceil().clamp(1, 3);
        for (final stroke in _strokes) {
          for (var i = 0; i < stroke.length; i++) {
            final p = stroke[i];
            final bx = (p.dx / cell).floor();
            final by = (p.dy / cell).floor();
            for (var dy = -rad; dy <= rad; dy++) {
              for (var dx = -rad; dx <= rad; dx++) {
                final cx = bx + dx;
                final cy = by + dy;
                if (cx < 0 || cy < 0 || cx >= n || cy >= n) continue;
                final center = Offset((cx + 0.5) * cell, (cy + 0.5) * cell);
                if ((center - p).distance <= side * 0.05) hit.add(cy * n + cx);
              }
            }
            if (i % 2 == 0) {
              sampled++;
              final x = p.dx.floor().clamp(0, side.toInt() - 1);
              final y = p.dy.floor().clamp(0, side.toInt() - 1);
              if (bytes[(y * side.toInt() + x) * 4 + 3] > 40) onGlyph++;
            }
          }
        }
        final coverage = glyph.isEmpty ? 1.0 : hit.intersection(glyph).length / glyph.length;
        final precision = sampled == 0 ? 0.0 : onGlyph / sampled;
        if (coverage >= 0.45 && precision >= 0.35) {
          stars = (coverage >= 0.75 && precision >= 0.65) ? 3 : 2;
          msg = stars == 3 ? 'Ідеально! $_name як у прописях! ⭐⭐⭐' : 'Гарно! $_name вийшла. ⭐⭐';
        } else {
          stars = 1;
          msg = 'Майже! Веди пальчиком по сірій літері ще раз. ⭐';
        }
      }
    } catch (_) {
      stars = 2;
      msg = 'Гарна спроба! $_name.';
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _stars = stars;
      _result = msg;
    });
    if (stars >= 2) {
      Speech.playSuccess();
    }
    Speech.say(msg);
  }

  Future<Uint8List?> _glyphBytes(double side) async {
    final s = side.toInt();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: ui.TextAlign.center))
      ..pushStyle(ui.TextStyle(
        color: const Color(0xFFFFFFFF),
        fontSize: side * 0.72,
        fontWeight: ui.FontWeight.w900,
        fontFamily: 'Nunito',
      ))
      ..addText(_glyph);
    final para = builder.build()..layout(ui.ParagraphConstraints(width: side));
    canvas.drawParagraph(para, Offset(0, (side - para.height) / 2));
    final img = await recorder.endRecording().toImage(s, s);
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    img.dispose();
    return data?.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Прописи ✍️')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: LayoutBuilder(
            builder: (context, c) {
              final side = (c.maxWidth - 40).clamp(220.0, 420.0);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ChoiceChip(
                              label: const Text('Літери'),
                              selected: _tab == 0,
                              onSelected: (_) => _select(0, 0),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Цифри'),
                              selected: _tab == 1,
                              onSelected: (_) => _select(1, 0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 46,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (var i = 0; i < _count; i++)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(_tab == 0
                                        ? ukrainianAlphabet[i].char
                                        : '${mathNumbers[i].digit}'),
                                    selected: _idx == i,
                                    onSelected: (_) => _select(_tab, i),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: side,
                          height: side,
                          decoration: BoxDecoration(
                            color: AppColors.paperOf(context),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: ink.withValues(alpha: 0.15), width: 2),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: GestureDetector(
                              onPanStart: (d) => setState(() => _current = [d.localPosition]),
                              onPanUpdate: (d) => setState(() => _current.add(d.localPosition)),
                              onPanEnd: (_) => setState(() {
                                _strokes.add(List<Offset>.from(_current));
                                _current = [];
                              }),
                              child: CustomPaint(
                                painter: _TracePainter(
                                  strokes: _strokes,
                                  current: _current,
                                  glyph: _glyph,
                                  side: side,
                                  guide: _guide,
                                  ink: ink,
                                ),
                                size: Size(side, side),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => setState(() {
                                _strokes.clear();
                                _current = [];
                                _result = null;
                              }),
                              icon: const Icon(Icons.cleaning_services_rounded),
                              label: const Text('Очистити'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => setState(() => _guide = !_guide),
                              icon: Icon(_guide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                              label: Text(_guide ? 'Підказка: увімк' : 'Підказка: вимк'),
                            ),
                            FilledButton.icon(
                              onPressed: _checking ? null : () => _check(side),
                              icon: _checking
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.check_rounded),
                              label: const Text('Перевірити'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _next,
                              icon: const Icon(Icons.skip_next_rounded),
                              label: const Text('Далі'),
                            ),
                          ],
                        ),
                        if (_result != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: (_stars >= 2 ? AppColors.teal : AppColors.coral).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _stars >= 2 ? AppColors.teal : AppColors.coral,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text('⭐' * _stars, style: const TextStyle(fontSize: 26)),
                                const SizedBox(height: 4),
                                Text(_result!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.w800, color: ink)),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text('Обведи сіру $_name пальчиком, потім тисни «Перевірити».',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700, color: ink.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({
    required this.strokes,
    required this.current,
    required this.glyph,
    required this.side,
    required this.guide,
    required this.ink,
  });
  final List<List<Offset>> strokes;
  final List<Offset> current;
  final String glyph;
  final double side;
  final bool guide;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontSize: side * 0.72,
          fontWeight: FontWeight.w900,
          fontFamily: 'Nunito',
          color: ink.withValues(alpha: guide ? 0.18 : 0.07),
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: side);
    tp.paint(canvas, Offset((side - tp.width) / 2, (side - tp.height) / 2));

    final strokePaint = Paint()
      ..color = AppColors.coral
      ..strokeWidth = side * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final s in [...strokes, current]) {
      if (s.length < 2) {
        if (s.length == 1) {
          canvas.drawCircle(s.first, side * 0.03, Paint()..color = AppColors.coral);
        }
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (var i = 1; i < s.length; i++) {
        path.lineTo(s[i].dx, s[i].dy);
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter old) =>
      old.strokes != strokes ||
      old.current != current ||
      old.glyph != glyph ||
      old.guide != guide ||
      old.side != side;
}
