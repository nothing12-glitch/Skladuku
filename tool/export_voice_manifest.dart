import 'dart:convert';
import 'dart:io';

import 'package:skladuku/alphabet_data.dart';
import 'package:skladuku/math_data.dart';
import 'package:skladuku/stories_data.dart';

void main() {
  final items = <Map<String, String>>[];
  var n = 0;
  void add(String text) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.isEmpty) return;
    items.add({'id': 'v${n++}', 'text': t});
  }

  for (final l in ukrainianAlphabet) {
    add(l.name);
    add(l.rhyme);
    add(l.char);
    add(l.lower);
  }
  for (final m in mathNumbers) {
    add(m.name);
    add(m.rhyme);
    add('${m.digit}');
  }
  for (final s in stories) {
    add(s.title);
    for (final m in RegExp(r'[^.!?…]+[.!?…]*').allMatches(s.text)) {
      add(m.group(0)!);
    }
  }

  const consonants = ['б','в','г','ґ','д','ж','з','к','л','м','н','п','р','с','т','ф','х','ц','ч','ш','щ'];
  const hardVowels = ['а','о','у','и','і','е'];
  const softVowels = ['я','ю','є','ї','і'];
  const apostropheVowels = ['я','ю','є','ї'];
  for (final c in consonants) {
    for (final v in hardVowels) {
      add('$c$v');
    }
    for (final v in softVowels) {
      add('$c$v');
    }
    for (final v in apostropheVowels) {
      add("$c'$v");
    }
  }
  for (final v in [...hardVowels, ...softVowels]) {
    add(v);
  }

  final seen = <String>{};
  final unique = items.where((e) => seen.add(e['text']!)).toList();
  final out = File('build/voice_manifest.json');
  out.parent.createSync(recursive: true);
  out.writeAsStringSync(jsonEncode(unique));
  stdout.writeln('exported ${unique.length} utterances');
}
