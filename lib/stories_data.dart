class Story {
  const Story({
    required this.id,
    required this.title,
    required this.emoji,
    required this.text,
  });
  final String id;
  final String title;
  final String emoji;
  final String text;

  List<String> get words => text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
}

const stories = <Story>[
  Story(
    id: 'kolobok',
    title: 'Колобок',
    emoji: '🟡',
    text: 'Жили-були дід та баба. Спекла баба колобок. Поклала на вікно. Колобок покотився. Зустрів зайця. Зустрів вовка. Зустрів ведмедя. Зустрів лисицю. Лисиця з\'їла колобка.',
  ),
  Story(
    id: 'rukavychka',
    title: 'Рукавичка',
    emoji: '🧤',
    text: 'Загубив дід рукавичку. Прибігла мишка. Поселилася в рукавичці. Прибігла жабка.
