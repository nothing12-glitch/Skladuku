import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../achievements.dart';
import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';

class _Speaker {
  const _Speaker(this.emoji, this.name, this.pitch);
  final String emoji;
  final String name;
  final double pitch;
}

const _owl = _Speaker('🦉', 'Совеня', 1.2);
const _moon = _Speaker('🌙', 'Місяць', 0.9);
const _bee = _Speaker('🐝', 'Бджілка', 1.3);
const _flower = _Speaker('🌸', 'Квітка', 1.1);
const _bunny = _Speaker('🐰', 'Зайчик', 1.15);
const _star = _Speaker('⭐', 'Зірочка', 1.35);
const _mom = _Speaker('👩', 'Мама', 1.05);
const _kid = _Speaker('🧒', 'Малюк', 1.2);
const _wind = _Speaker('🌬️', 'Вітер', 0.9);
const _leaf = _Speaker('🍃', 'Листочок', 1.25);
const _narr = _Speaker('🌌', '', 1.0);

class _Line {
  const _Line(this.speaker, this.text);
  final _Speaker speaker;
  final String text;
}

class _NightTale {
  const _NightTale(this.id, this.emoji, this.title, this.lines);
  final String id;
  final String emoji;
  final String title;
  final List<_Line> lines;
}

const _tales = <_NightTale>[
  _NightTale('n1', '🌙', 'Місяць і совеня', [
    _Line(_narr, 'Тиха ніч опустилася на ліс. Усе спить, тільки маленьке совеня не спить.'),
    _Line(_owl, 'Місяцю, місяцю, чому ти такий круглий і жовтий?'),
    _Line(_moon, 'Бо я сир, який ніхто не з’їв. Жартую, совенятко. Я — твоє нічне світло.'),
    _Line(_owl, 'А ти не втомлюєшся світити щоночі?'),
    _Line(_moon, 'Ні. Коли ти дивишся на мене, я світлю ще тепліше.'),
    _Line(_narr, 'Совеня позіхнуло, склало крила і заплющило очі.'),
    _Line(_owl, 'Добраніч, місяцю. Світи мені у снах.'),
    _Line(_moon, 'Добраніч, совенятко. Я поруч.'),
  ]),
  _NightTale('n2', '🐝', 'Бджілка і нічна квітка', [
    _Line(_narr, 'Бджілка літала цілий день і втомилася. Вона сіла на пелюстку квітки.'),
    _Line(_bee, 'Квітко, я більше не можу літати. Крила гудуть, як старий джміль.'),
    _Line(_flower, 'То відпочинь у мене. Я закрию пелюстки, як ковдру.'),
    _Line(_bee, 'А тобі не холодно спати самій?'),
    _Line(_flower, 'Тепер ні. Ти грієш мене, як маленьке сонце.'),
    _Line(_narr, 'Пелюстки стулилися. Всередині було тепло і пахло медом.'),
    _Line(_bee, 'Добраніч, квітко. Завтра я принесу тобі найсолодший пилок.'),
    _Line(_flower, 'Добраніч, бджілко. Спи солодко, як мед.'),
  ]),
  _NightTale('n3', '🐰', 'Зайчик і зірочка', [
    _Line(_narr, 'Зайчик дивився у небо і раптом побачив, що одна зірочка блимає нерівно.'),
    _Line(_bunny, 'Зірочко, чому ти блимаєш так тихо?'),
    _Line(_star, 'Бо я найменша. Мене майже не видно серед великих зірок.'),
    _Line(_bunny, 'А я тебе бачу! Ось тут, над ялинкою!'),
    _Line(_star, 'Правда? Тоді я світитиму яскравіше. Дивись!'),
    _Line(_narr, 'Зірочка спалахнула рівним теплим світлом, як маленький ліхтарик.'),
    _Line(_bunny, 'Тепер я щовечора шукатиму тебе першу.'),
    _Line(_star, 'А я світитиму тобі дорогу додому. Добраніч, зайчику.'),
  ]),
  _NightTale('n4', '👩', 'Мама і малюк', [
    _Line(_narr, 'Малюк лежав у ліжку і крутився, як дзиґа.'),
    _Line(_kid, 'Мамо, я не хочу спати. Я хочу гратися ще трішки!'),
    _Line(_mom, 'А твої оченята вже просять подушку. Чуєш, як вони шепочуть?'),
    _Line(_kid, 'Не чую. Вони кажуть «ще одну казку»!'),
    _Line(_mom, 'Добре. Одна казка. Але потім оченята закриються, як дверцята.'),
    _Line(_narr, 'Мама розповіла казку про совеня і місяць. Малюк слухав і позіхав.'),
    _Line(_kid, 'Мамо… казка закінчилася… а я вже… сплю…'),
    _Line(_mom, 'Спи, моє сонечко. Я поруч, до самого ранку.'),
  ]),
  _NightTale('n5', '🍃', 'Вітер і листочок', [
    _Line(_narr, 'Останній листочок тримався на гілці і боявся відпустити.'),
    _Line(_leaf, 'Вітре, я боюся падати. А що, як я нікому не потрібен?'),
    _Line(_wind, 'Я підхоплю тебе і покладу м’яко, під саму ялинку.'),
    _Line(_leaf, 'А там тепло?'),
    _Line(_wind, 'Там сніг буде як ковдра, а навесні ти станеш землею для нової квітки.'),
    _Line(_narr, 'Листочок відпустив гілку. Вітер підхопив його, як долоня.'),
    _Line(_leaf, 'Я лечу! Вітре, це не падіння, це політ!'),
    _Line(_wind, 'Спи, листочку. Навесні ми знову зустрінемося.'),
  ]),
];

class NightStoriesScreen extends StatelessWidget {
  const NightStoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return Scaffold(
      backgroundColor: const Color(0xFF141021),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141021),
        foregroundColor: const Color(0xFFFFF3D6),
        title: const Text('На ніч 🌙'),
      ),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2B2350), Color(0xFF1A1633)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFF5C6BC0).withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Text('🌙', style: TextStyle(fontSize: 44)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Тихі казки перед сном',
                              style: TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFFFFF3D6))),
                          const SizedBox(height: 4),
                          Text('Повільний голос, теплі кольори, нічні герої. '
                              'Тапни репліку — почуєш її голосом персонажа.',
                              style: TextStyle(
                                  fontSize: 13, color: const Color(0xFFFFF3D6).withValues(alpha: 0.75))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final t in _tales)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => NightReader(tale: t))),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF221C3A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: s.isStoryRead(t.id)
                              ? const Color(0xFF7E6BFF)
                              : const Color(0xFFFFF3D6).withValues(alpha: 0.12),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(t.emoji, style: const TextStyle(fontSize: 38)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(t.title,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFFFF3D6))),
                          ),
                          if (s.isStoryRead(t.id))
                            const Text('✅', style: TextStyle(fontSize: 20))
                          else
                            const Icon(Icons.play_circle_outline_rounded, color: Color(0xFF9F8FFF), size: 30),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NightReader extends StatefulWidget {
  const NightReader({super.key, required this.tale});
  final _NightTale tale;
  @override
  State<NightReader> createState() => _NightReaderState();
}

class _NightReaderState extends State<NightReader> {
  final List<GlobalKey> _keys = [];
  final ScrollController _scroll = ScrollController();
  int _current = -1;
  bool _playing = false;
  bool _stopped = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.tale.lines.length; i++) {
      _keys.add(GlobalKey());
    }
  }

  @override
  void dispose() {
    _stopped = true;
    Speech.stop();
    _scroll.dispose();
    super.dispose();
  }

  void _reveal(int i) {
    final ctx = _keys[i].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), alignment: 0.45);
    }
  }

  Future<void> _playAll() async {
    if (_playing) return;
    setState(() {
      _playing = true;
      _stopped = false;
      _finished = false;
    });
    for (var i = 0; i < widget.tale.lines.length; i++) {
      if (!mounted || _stopped) return;
      setState(() => _current = i);
      _reveal(i);
      final line = widget.tale.lines[i];
      await Speech.say(line.text, rate: 0.32, pitch: line.speaker.pitch);
      if (!mounted || _stopped) return;
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    if (!mounted) return;
    setState(() {
      _playing = false;
      _finished = true;
      _current = -1;
    });
    final st = context.read<AppSettings>();
    if (!st.isStoryRead(widget.tale.id)) st.markStoryRead(widget.tale.id);
    checkAchievements(context);
  }

  void _stop() {
    _stopped = true;
    Speech.stop();
    setState(() {
      _playing = false;
      _current = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    const cream = Color(0xFFFFF3D6);
    return Scaffold(
      backgroundColor: const Color(0xFF141021),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141021),
        foregroundColor: cream,
        title: Text('${widget.tale.emoji} ${widget.tale.title}'),
      ),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(18),
                  children: [
                    for (var i = 0; i < widget.tale.lines.length; i++)
                      Padding(
                        key: _keys[i],
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _bubble(widget.tale.lines[i], i, cream),
                      ),
                    if (_finished)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2350),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF7E6BFF)),
                        ),
                        child: const Text('🌙 Казку прочитано. Солодких снів!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: cream)),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1730),
                  border: Border(top: BorderSide(color: cream.withValues(alpha: 0.1))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_playing)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF7E6BFF),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _playAll,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Читати всю казку'),
                      )
                    else
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF3A3160),
                          foregroundColor: cream,
                        ),
                        onPressed: _stop,
                        icon: const Icon(Icons.stop_rounded),
                        label: const Text('Зупинити'),
                      ),
                    const SizedBox(width: 10),
                    ValueListenableBuilder<bool>(
                      valueListenable: Speech.muted,
                      builder: (context, muted, _) => IconButton(
                        tooltip: muted ? 'Увімкнути звук' : 'Вимкнути звук',
                        color: cream,
                        icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                        onPressed: () => Speech.setMuted(!muted),
                      ),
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

  Widget _bubble(_Line line, int i, Color cream) {
    final active = _current == i;
    final narrator = line.speaker == _narr;
    return GestureDetector(
      onTap: _playing ? null : () => Speech.say(line.text, rate: 0.34, pitch: line.speaker.pitch),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF3A3160) : const Color(0xFF221C3A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? const Color(0xFF9F8FFF) : cream.withValues(alpha: 0.08),
            width: active ? 2 : 1,
          ),
        ),
        child: narrator
            ? Text(line.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    height: 1.45,
                    color: cream.withValues(alpha: 0.8)))
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.speaker.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(line.speaker.name,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF9F8FFF))),
                        const SizedBox(height: 3),
                        Text(line.text,
                            style: TextStyle(fontSize: 17, height: 1.45, color: cream)),
                      ],
                    ),
                  ),
                  Icon(active ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                      color: active ? const Color(0xFF9F8FFF) : cream.withValues(alpha: 0.4), size: 22),
                ],
              ),
      ),
    );
  }
}
