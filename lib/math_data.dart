class MathNumber {
  const MathNumber({
    required this.digit,
    required this.name,
    required this.emoji,
    required this.rhyme,
  });
  final int digit;
  final String name;
  final String emoji;
  final String rhyme;
}

const mathNumbers = <MathNumber>[
  MathNumber(digit: 0, name: 'Нуль', emoji: '⭕', rhyme: 'Нуль — це порожнеча,\nнічого немає.'),
  MathNumber(digit: 1, name: 'Один', emoji: '☝️', rhyme: 'Один — як палець,\nодин такий на світі.'),
  MathNumber(digit: 2, name: 'Два', emoji: '🦆', rhyme: 'Два — як каченята,\nпара разом плаває.'),
  MathNumber(digit: 3, name: 'Три', emoji: '🍀', rhyme: 'Три — конюшина,\nтри листочки разом.'),
  MathNumber(digit: 4, name: 'Чотири', emoji: '🍂', rhyme: 'Чотири — пори року,\nзима, весна, літо, осінь.'),
  MathNumber(digit: 5, name: "П'ять", emoji: '🖐️', rhyme: "П'ять — пальців на руці,\nодин, два, три, чотири, п'ять!"),
  MathNumber(digit: 6, name: 'Шість', emoji: '🎲', rhyme: 'Шість — граней у кубика,\nкидаєш і граєш.'),
  MathNumber(digit: 7, name: 'Сім', emoji: '🌈', rhyme: 'Сім — кольорів у веселці,\nчервоний, оранжевий, жовтий...'),
  MathNumber(digit: 8, name: 'Вісім', emoji: '🐙', rhyme: 'Вісім — ніжок у восьминога,\nплаває в морі.'),
  MathNumber(digit: 9, name: "Дев'ять", emoji: '🎈', rhyme: "Дев'ять — кульок повітряних,\nлетять у небо."),
  MathNumber(digit: 10, name: 'Десять', emoji: '👐', rhyme: 'Десять — пальців на двох руках,\nвсі разом!'),
];

class CountingProblem {
  const CountingProblem(this.emoji, this.count);
  final String emoji;
  final int count;
}

const countingProblems = <CountingProblem>[
  CountingProblem('🍎', 3),
  CountingProblem('🐟', 5),
  CountingProblem('🌸', 4),
  CountingProblem('🦋', 6),
  CountingProblem('🍓', 7),
  CountingProblem('🐠', 2),
  CountingProblem('🌺', 8),
  CountingProblem('🍊', 9),
  CountingProblem('🐞', 1),
  CountingProblem('🍇', 10),
];

class MathProblem {
  const MathProblem(this.a, this.b, this.answer);
  final int a;
  final int b;
  final int answer;
}

const mathProblems = <MathProblem>[
  MathProblem(1, 1, 2),
  MathProblem(2, 1, 3),
  MathProblem(3, 2, 5),
  MathProblem(4, 1, 5),
  MathProblem(2, 3, 5),
  MathProblem(5, 2, 7),
  MathProblem(3, 4, 7),
  MathProblem(6, 3, 9),
  MathProblem(4, 5, 9),
  MathProblem(5, 5, 10),
];
