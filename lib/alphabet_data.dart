class Letter {
  const Letter({
    required this.char,
    required this.lower,
    required this.name,
    required this.emoji,
    required this.rhyme,
    this.isSoft = false,
    this.isSpecial = false,
  });
  final String char;
  final String lower;
  final String name;
  final String emoji;
  final String rhyme;
  final bool isSoft;
  final bool isSpecial;
}

const ukrainianAlphabet = <Letter>[
  Letter(char: 'А', lower: 'а', name: 'А', emoji: '🍉', rhyme: 'А — як арбуз смачний,\nсолодкий і великий.'),
  Letter(char: 'Б', lower: 'б', name: 'Бе', emoji: '🐝', rhyme: 'Б — бджілка дзижчить,\nмед у вулик несе.'),
  Letter(char: 'В', lower: 'в', name: 'Ве', emoji: '🐦', rhyme: 'В — ворон каркнув:\n«Кар-р-р! Добрий день!»'),
  Letter(char: 'Г', lower: 'г', name: 'Ге', emoji: '🪿', rhyme: 'Г — гусак гогоче,\nкрильцями лопоче.'),
  Letter(char: 'Ґ', lower: 'ґ', name: 'Ґе', emoji: '🔘', rhyme: 'Ґ — ґудзик на сорочці,\nтримає комір міцно.'),
  Letter(char: 'Д', lower: 'д', name: 'Де', emoji: '🌳', rhyme: 'Д — дятел дзьобом цок-цок,\nлікує дерево.'),
  Letter(char: 'Е', lower: 'е', name: 'Е', emoji: '🦣', rhyme: 'Е — ему великий,\nдовгошиїй і смішний.'),
  Letter(char: 'Є', lower: 'є', name: 'Є', emoji: '🌲', rhyme: 'Є — ялинка зелена,\nпаще хвої та смоли.'),
  Letter(char: 'Ж', lower: 'ж', name: 'Же', emoji: '🪲', rhyme: 'Ж — жук дзижчить у траві,\nблищить спинка на сонці.'),
  Letter(char: 'З', lower: 'з', name: 'Зе', emoji: '🐰', rhyme: 'З — зайчик стриба-стриба,\nвушка вгору стирчать.'),
  Letter(char: 'И', lower: 'и', name: 'И', emoji: '🦃', rhyme: 'И — індик ходить пишно,\nхвіст розпустив віялом.'),
  Letter(char: 'І', lower: 'і', name: 'І', emoji: '🧸', rhyme: 'І — іграшка у дитини,\nвесело грається.'),
  Letter(char: 'Ї', lower: 'ї', name: 'Ї', emoji: '🦔', rhyme: 'Ї — їжак колючий,\nяблуко на спині несе.'),
  Letter(char: 'Й', lower: 'й', name: 'Йот', emoji: '🪀', rhyme: 'Й — йо-йо крутиться,\nвгору-вниз летить.'),
  Letter(char: 'К', lower: 'к', name: 'Ка', emoji: '🐱', rhyme: 'К — кіт мур-мур-мур,\nна коліна ліг.'),
  Letter(char: 'Л', lower: 'л', name: 'Ел', emoji: '🦁', rhyme: 'Л — лев гарчить могутньо,\nцар звірів він.'),
  Letter(char: 'М', lower: 'м', name: 'Ем', emoji: '🐭', rhyme: 'М — мишка шурх-шурх,\nсир у нірку тягне.'),
  Letter(char: 'Н', lower: 'н', name: 'Ен', emoji: '🦏', rhyme: 'Н — носоріг могутній,\nріг на носі носить.'),
  Letter(char: 'О', lower: 'о', name: 'О', emoji: '🦌', rhyme: 'О — олень гіллястий,\nроги як крона дерева.'),
  Letter(char: 'П', lower: 'п', name: 'Пе', emoji: '🐓', rhyme: 'П — півень кукурікає,\nсонце зустрічає.'),
  Letter(char: 'Р', lower: 'р', name: 'Ер', emoji: '🐟', rhyme: 'Р — рибка пливе-пливе,\nхвостиком виляє.'),
  Letter(char: 'С', lower: 'с', name: 'Ес', emoji: '🐘', rhyme: 'С — слон великий-великий,\nхоботом поливає.'),
  Letter(char: 'Т', lower: 'т', name: 'Те', emoji: '🐯', rhyme: 'Т — тигр смугастий,\nтихо в траві крадеться.'),
  Letter(char: 'У', lower: 'у', name: 'У', emoji: '🐍', rhyme: 'У — удав довгий-довгий,\nпо дереву повзе.'),
  Letter(char: 'Ф', lower: 'ф', name: 'Еф', emoji: '🦩', rhyme: 'Ф — фламінго рожевий,\nна одній нозі стоїть.'),
  Letter(char: 'Х', lower: 'х', name: 'Ха', emoji: '🐹', rhyme: 'Х — хом\'як щоки набиває,\nзернятка ховає.'),
  Letter(char: 'Ц', lower: 'ц', name: 'Це', emoji: '🐐', rhyme: 'Ц — цапок бородатий,\nрогами бодається.'),
  Letter(char: 'Ч', lower: 'ч', name: 'Че', emoji: '🐛', rhyme: 'Ч — черв\'як ховається,\nпід листочком сидить.'),
  Letter(char: 'Ш', lower: 'ш', name: 'Ша', emoji: '🗄️', rhyme: 'Ш — шафа велика,\nодяг у ній висить.'),
  Letter(char: 'Щ', lower: 'щ', name: 'Ща', emoji: '🐟', rhyme: 'Щ — щука зубата,\nу річці ховається.'),
  Letter(char: 'Ь', lower: 'ь', name: 'М\'який знак', emoji: '🪶', rhyme: 'Ь — м\'який знак,\nсам не звучить,\nа літеру м\'якшить.', isSpecial: true),
  Letter(char: 'Ю', lower: 'ю', name: 'Ю', emoji: '🪀', rhyme: 'Ю — юла крутиться,\nдзиґа весела.'),
  Letter(char: 'Я', lower: 'я', name: 'Я', emoji: '🍎', rhyme: 'Я — яблуко червоне,\nсоковите і смачне.'),
];
