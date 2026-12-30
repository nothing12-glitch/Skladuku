import 'package:flutter/material.dart';

import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

const _twisters = <String>[
  'Босий хлопець сіно косить, роса росить ноги босі.',
  'Летів горобець через безверхий хлівець, ніс без черевця горобець.',
  'Сів шпак на шпаківню, заспівав шпак півню: «Так ти вмієш, як я, а я так не вмію, як ти».',
  'Ой був собі коточок, украв собі клубочок та й сховався у куточок.',
  'Бабин біб розцвів у дощ — буде бабі біб у борщ.',
  'Хитру сороку спіймати морока, а на сорок сорок — сорок морок.',
  'Водовоз віз воду з водопроводу, а возовик віз віз з-під водопроводу.',
  'Три трактористи в тракторі три трактори ремонтували.',
  'Клав Клим комину, а Килина клала в комин дрова.',
  'Гуска гогоче, гусак гикає, а порося пхикає під парканом.',
  'Качать качалки вовну, прядуть пряхи нитки, тчуть ткачі полотно.',
  'Вздовж узбіччя йдуть пішоходи, а вздовж дороги їдуть дрововози.',
  'Їжачку їжа: молочко в мисочці, яєчко й шматочок хліба.',
  'Скрипить скам’їчка, скрипить стілець, а скрипка грає прощальну.',
  'Щука щуриться на щепку, а щепка пливе, бо не важка.',
  'Праска прасує спідничку, а бабуся вяже онуку рукавичку.',
  'Ходив Гаркуша трішки, трішки за горами, за лісами, за ріками.',
  'Ведмідь у боровину лізе, боровинку бере, а бор не помічає.',
  'Сич сидить на сучку й сиче: «Сідай, сіренький, сюди!»',
  'Дрозд дзюркотить, дятел дзьобом дребезжить по колоді.',
  'На горі горіх, під горіхом гніздо, а в гнізді горобці горлають.',
  'Чотири чоботарі чинили чоботи чотирьом чумаченям.',
  'Свистять свистки, свистять соловії, а свистун свистить на солов’їв.',
  'Тче полотно Тетянка, а верстат так і цока, так і клаца.',
  'Ковала залізо ковалька — вийшли гачки та пряжки.',
  'Мала Маланка марила, щоб малина дозріла до Миколи.',
  'Жабка скакала, а журавель ждав, ждав та й не дождався.',
  'Щедрий вечір, щедрівки щебечуть, а щедрі діти щедро щедрують.',
];

class TwistersScreen extends StatefulWidget {
  const TwistersScreen({super.key});
  @override
  State<TwistersScreen> createState() => _TwistersScreenState();
}

class _TwistersScreenState extends State<TwistersScreen> {
  int _index = 0;
  final Set<int> _practiced = {};
  bool _busy = false;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  Future<void> _speak(double rate) async {
    if (_busy) return;
    setState(() => _busy = true);
    _practiced.add(_index);
    await Speech.say(_twisters[_index], rate: rate);
    if (mounted) setState(() => _busy = false);
  }

  void _go(int delta) {
    Speech.stop();
    setState(() {
      _index = (_index + delta) % _twisters.length;
      if (_index < 0) _index += _twisters.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Скоромовки 👅')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 760,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Chip(label: Text('${_index + 1} / ${_twisters.length}')),
                    const SizedBox(width: 8),
                    Chip(label: Text('Вимовлено: ${_practiced.length}')),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      key: ValueKey(_index),
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.coral.withValues(alpha: 0.15),
                            AppColors.grape.withValues(alpha: 0.12),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.coral.withValues(alpha: 0.4), width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('👅', style: TextStyle(fontSize: 52)),
                          const SizedBox(height: 14),
                          Text(_twisters[_index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w900, height: 1.5, color: ink)),
                          const SizedBox(height: 14),
                          Text('Послухай, а потім повтори вголос!',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700, color: ink.withValues(alpha: 0.6))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Попередня',
                      icon: const Icon(Icons.skip_previous_rounded, size: 34),
                      onPressed: () => _go(-1),
                    ),
                    const SizedBox(width: 6),
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : () => _speak(0.3),
                      icon: const Text('🐢', style: TextStyle(fontSize: 20)),
                      label: const Text('Повільно'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _busy ? null : () => _speak(0.45),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Нормально'),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Наступна',
                      icon: const Icon(Icons.skip_next_rounded, size: 34),
                      onPressed: () => _go(1),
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
}
