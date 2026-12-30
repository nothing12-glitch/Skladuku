import 'dart:math';

import 'package:flutter/material.dart';

import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class _Option {
  const _Option(this.emoji, this.label);
  final String emoji;
  final String label;
}

class _Riddle {
  const _Riddle(this.text, this.options, this.correct);
  final String text;
  final List<_Option> options;
  final int correct;
}

const _riddles = <_Riddle>[
  _Riddle('Влітку сіренький, а взимку біленький. Хто це?',
      [_Option('🐰', 'Зайчик'), _Option('🐻', 'Ведмідь'), _Option('🦊', 'Лисиця'), _Option('🐱', 'Кіт')], 0),
  _Riddle('Без рук, без ніг, а малює на вікні.',
      [_Option('🌧️', 'Дощ'), _Option('❄️', 'Мороз'), _Option('🌬️', 'Вітер'), _Option('☀️', 'Сонце')], 1),
  _Riddle('Стоїть у полі дім, у домі тому мед і грім.',
      [_Option('🐝', 'Вулик'), _Option('🏠', 'Хата'), _Option('🌳', 'Дерево'), _Option('🚜', 'Трактор')], 0),
  _Riddle('Червоний носик у землі сидить, а зелений хвостик надворі стирчить.',
      [_Option('🍎', 'Яблуко'), _Option('🥕', 'Морква'), _Option('🍅', 'Помідор'), _Option('🎃', 'Гарбуз')], 1),
  _Riddle('Вночі світить, а вдень спить. Не лампа, а світить.',
      [_Option('⭐', 'Зірка'), _Option('🌙', 'Місяць'), _Option('💡', 'Лампа'), _Option('🔥', 'Вогонь')], 1),
  _Riddle('Сама не літає, а крила має. Хто це?',
      [_Option('🐦', 'Птах'), _Option('✈️', 'Літак'), _Option('🍃', 'Листочок'), _Option('🪁', 'Повітряний змій')], 2),
  _Riddle('У воді родиться, а води боїться.',
      [_Option('🐟', 'Риба'), _Option('🧂', 'Сіль'), _Option('⛵', 'Човен'), _Option('🧊', 'Лід')], 1),
  _Riddle('Дві сестри до одного брата в гості ходять: одна влітку, одна взимку.',
      [_Option('🌞', 'Сонце і місяць'), _Option('❄️', 'Сніг і дощ'), _Option('🌡️', 'Тепло і холод'), _Option('🌸', 'Квітка і листя')], 2),
  _Riddle('Хто без сокири, без клина, а мости будує?',
      [_Option('🕷️', 'Павук'), _Option('🌈', 'Веселка'), _Option('🐜', 'Мураха'), _Option('🧊', 'Мороз')], 3),
  _Riddle('Маленький, сіренький, по полю бігає, зернята збирає.',
      [_Option('🐭', 'Мишка'), _Option('🐦', 'Горобчик'), _Option('🐰', 'Зайчик'), _Option('🐿️', 'Білка')], 1),
  _Riddle('Що росте догори ногами?',
      [_Option('🌳', 'Дерево'), _Option('🥕', 'Морква'), _Option('🧊', 'Бурулька'), _Option('🍄', 'Гриб')], 2),
  _Riddle('Не їсть, не п’є, а все одно ходить і б’є.',
      [_Option('🕰️', 'Годинник'), _Option('💓', 'Серце'), _Option('🚂', 'Поїзд'), _Option('🥁', 'Барабан')], 0),
  _Riddle('Біжить і не втомлюється, стоїть і не зупиняється.',
      [_Option('🐇', 'Заєць'), _Option('⛰️', 'Гора'), _Option('🌊', 'Річка'), _Option('🚂', 'Потяг')], 2),
  _Riddle('І влітку, і взимку в зеленій соритці стоїть.',
      [_Option('🌲', 'Ялинка'), _Option('🍂', 'Клен'), _Option('🌾', 'Пшениця'), _Option('🍎', 'Яблуня')], 0),
  _Riddle('Круглий, як м’ячик, зелений зовні, а всередині червоний і солодкий.',
      [_Option('🎃', 'Гарбуз'), _Option('🥒', 'Огірок'), _Option('🍎', 'Яблуко'), _Option('🍉', 'Кавун')], 3),
  _Riddle('Несе свою хатку на спині й усе одно спізнюється.',
      [_Option('🐢', 'Черепаха'), _Option('🐌', 'Равлик'), _Option('🐝', 'Бджілка'), _Option('🐘', 'Слон')], 1),
  _Riddle('З неба білий летить, на долоні водичкою стає.',
      [_Option('🌧️', 'Дощ'), _Option('🌫️', 'Туман'), _Option('❄️', 'Сніг'), _Option('🌈', 'Веселка')], 2),
  _Riddle('Має стрижень, та не олівець; має листя, та не книжка.',
      [_Option('🌳', 'Дерево'), _Option('📒', 'Зошит'), _Option('🌽', 'Кукурудза'), _Option('🍝', 'Локшина')], 0),
  _Riddle('Літає, а не птах; гуде, а не дзвінок; кусає, а не пес.',
      [_Option('🐝', 'Бджола'), _Option('🦋', 'Метелик'), _Option('🐶', 'Цуценя'), _Option('🦟', 'Комар')], 3),
  _Riddle('Маленький, тоненький, а великі двері відмикає.',
      [_Option('🚪', 'Двері'), _Option('🔑', 'Ключ'), _Option('🔒', 'Замок'), _Option('🪟', 'Вікно')], 1),
  _Riddle('Сім сестер у різному вбранні стають на небі після дощу.',
      [_Option('🌈', 'Веселка'), _Option('☀️', 'Сонце'), _Option('🌙', 'Місяць'), _Option('⛅', 'Хмара')], 0),
  _Riddle('Хто її розіб’є та почне шукати, той і сльози вите.',
      [_Option('🥕', 'Морква'), _Option('🥔', 'Картопля'), _Option('🧅', 'Цибуля'), _Option('🍆', 'Баклажан')], 2),
  _Riddle('Розкриється — сховає від дощу; закриється — складеш у шафу.',
      [_Option('🧢', 'Кепка'), _Option('🪟', 'Вікно'), _Option('👢', 'Чобітки'), _Option('☂️', 'Парасолька')], 3),
  _Riddle('Маленький, їдкий, у борщ проситься та від застуди боронить.',
      [_Option('🧄', 'Часник'), _Option('🧅', 'Цибуля'), _Option('🌶️', 'Перець'), _Option('🥬', 'Капуста')], 0),
  _Riddle('Вийде — день настане, сяде — ніч приходить.',
      [_Option('🌙', 'Місяць'), _Option('☀️', 'Сонце'), _Option('💡', 'Лампа'), _Option('🔥', 'Вогнище')], 1),
  _Riddle('Не дитина, а каже казки; має сторінки, та не зошит.',
      [_Option('📦', 'Скриня'), _Option('🧸', 'Іграшка'), _Option('📖', 'Книжка'), _Option('🖼️', 'Картинка')], 2),
  _Riddle('Малює-малює та сам коротшає.',
      [_Option('✏️', 'Олівець'), _Option('🖍️', 'Крейда'), _Option('🖌️', 'Пензель'), _Option('🪡', 'Голка')], 0),
  _Riddle('Чотири брати йдуть один за одним, а наздогнати не можуть.',
      [_Option('🍂', 'Пори року'), _Option('🖐️', 'Пальці'), _Option('🚂', 'Вагони'), _Option('🌙', 'Місяці')], 0),
  _Riddle('Крутиться-вертиться, а з місця не йде.',
      [_Option('🌀', 'Юла'), _Option('⚽', 'М’яч'), _Option('🪁', 'Повітряний змій'), _Option('🧸', 'Ведмедик')], 0),
  _Riddle('У коробці мирно сплять, а вийдуть — дім ставлять.',
      [_Option('🧱', 'Кубики'), _Option('📚', 'Книжки'), _Option('🥚', 'Яйця'), _Option('🧦', 'Шкарпетки')], 0),
  _Riddle('Стоять у баночці різні кольори, а візьмеш пензель — ідуть малювати.',
      [_Option('🎨', 'Фарби'), _Option('🍬', 'Цукерки'), _Option('🧶', 'Нитки'), _Option('💧', 'Краплі')], 0),
  _Riddle('Одна голівка, а сто сорочок має, і кожну сама змінює.',
      [_Option('🥬', 'Капуста'), _Option('🧅', 'Цибуля'), _Option('🌽', 'Кукурудза'), _Option('🍄', 'Грибок')], 0),
  _Riddle('Дім на колесах по рейках біжить і димом села обжене.',
      [_Option('🚂', 'Потяг'), _Option('🚌', 'Автобус'), _Option('🚗', 'Таксі'), _Option('🚲', 'Велосипед')], 0),
  _Riddle('Літаю без крил, бо за ниточку прив’язаний до дитячої долоні.',
      [_Option('🪁', 'Повітряний змій'), _Option('🎈', 'Кулька'), _Option('🛩️', 'Літак'), _Option('🦅', 'Орел')], 0),
  _Riddle('Не має ніг, а біжить; не має голосу, а в каміння дзвонить.',
      [_Option('💧', 'Річка'), _Option('🌬️', 'Вітер'), _Option('⛰️', 'Камінь'), _Option('🔥', 'Вогонь')], 0),
  _Riddle('То повний, то ріжки показує, а вдень ховається за сонцем.',
      [_Option('🌙', 'Місяць'), _Option('☀️', 'Сонце'), _Option('🏐', 'М’яч'), _Option('🧀', 'Сир')], 0),
  _Riddle('Не бачиш і не чуєш, а вікна відчиняє й листям жбурляє.',
      [_Option('🌬️', 'Вітер'), _Option('🚪', 'Двері'), _Option('🍂', 'Листок'), _Option('🌧️', 'Дощ')], 0),
  _Riddle('М’які вушка, коричнева спинка; у ліжку поруч спить до ранку.',
      [_Option('🧸', 'Ведмедик'), _Option('🐶', 'Песик'), _Option('🪆', 'Лялька'), _Option('🐰', 'Зайчик')], 0),
];

class RiddlesScreen extends StatefulWidget {
  const RiddlesScreen({super.key});
  @override
  State<RiddlesScreen> createState() => _RiddlesScreenState();
}

class _RiddlesScreenState extends State<RiddlesScreen> {
  final Random _rnd = Random();
  late List<_Riddle> _order;
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _locked = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  void _restart() {
    _order = List<_Riddle>.from(_riddles)..shuffle(_rnd);
    _index = 0;
    _score = 0;
    _done = false;
    _startRound();
  }

  void _startRound() {
    _picked = null;
    _locked = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Speech.say(_order[_index].text);
    });
  }

  void _tap(int i) {
    if (_locked || _done) return;
    final r = _order[_index];
    setState(() => _picked = i);
    if (i == r.correct) {
      setState(() {
        _locked = true;
        _score++;
      });
      Speech.say('Правильно! ${r.options[r.correct].label}.');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _index++;
          if (_index >= _order.length) {
            _done = true;
          } else {
            _startRound();
          }
        });
      });
    } else {
      Speech.playError();
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => _picked = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final r = _done ? null : _order[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Загадки ❓')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 720,
          child: _done
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🦉', style: TextStyle(fontSize: 96)),
                    const SizedBox(height: 12),
                    Text('Відгадано: $_score з ${_riddles.length}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(_score >= 10 ? 'Сова пишається тобою! ⭐⭐⭐' : 'Чудова тренування розуму! ⭐',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: ink)),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => setState(_restart),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Ще раз'),
                    ),
                  ],
                )
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Chip(label: Text('Загадка ${_index + 1} / ${_order.length}')),
                          const SizedBox(width: 8),
                          Chip(label: Text('⭐ $_score')),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.grape.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.grape.withValues(alpha: 0.5), width: 2),
                        ),
                        child: Column(
                          children: [
                            const Text('🦉', style: TextStyle(fontSize: 44)),
                            const SizedBox(height: 8),
                            Text(r!.text,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.4, color: ink)),
                            const SizedBox(height: 8),
                            IconButton(
                              tooltip: 'Прослухати ще раз',
                              icon: const Icon(Icons.volume_up_rounded, size: 30),
                              onPressed: () => Speech.say(r.text),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.5,
                          children: [
                            for (var i = 0; i < r.options.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                decoration: BoxDecoration(
                                  color: _picked == i
                                      ? (i == r.correct ? AppColors.teal : AppColors.coral)
                                      : AppColors.paperOf(context),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: ink.withValues(alpha: 0.12), width: 2),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () => _tap(i),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(r.options[i].emoji, style: const TextStyle(fontSize: 40)),
                                        const SizedBox(height: 4),
                                        Text(r.options[i].label,
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: _picked == i ? Colors.white : ink)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
