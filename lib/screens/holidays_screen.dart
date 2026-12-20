import 'package:flutter/material.dart';

import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class _Pack {
  const _Pack(this.emoji, this.title, this.color, this.words, this.tale);
  final String emoji;
  final String title;
  final Color color;
  final List<List<String>> words;
  final String tale;
}

const _packs = <_Pack>[
  _Pack('🎄', 'Різдво', Color(0xFF2E7D32), [
    ['ялинка', '🎄'], ['зірка', '⭐'], ['колядка', '🎶'], ['дідух', '🌾'],
    ['кутя', '🥣'], ['вертеп', '🎭'], ['подарунок', '🎁'], ['сніг', '❄️'],
  ], 'Напередодні Різдва діти несли дідуха до хати. '
      'На небі зійшла перша зірка, і мама поставила на стіл кутю. '
      'За вікном співали колядки, а ялинка світила вогниками, як маленьке сонце.'),
  _Pack('🐣', 'Великдень', Color(0xFFFFA94D), [
    ['писанка', '🥚'], ['кошик', '🧺'], ['паска', '🍞'], ['верба', '🌿'],
    ['курча', '🐣'], ['зайчик', '🐰'], ['свято', '🎉'], ['весна', '🌸'],
  ], 'Вранці мама дістала з кошика писанки — червоні, жовті, зелені. '
      'Тато приніс вербу, а баба спекла паску. '
      'На подвір’ї цвірінькали курчата, і весна сміялася сонцем.'),
  _Pack('🇺🇦', 'День Незалежності', Color(0xFF4DABF7), [
    ['прапор', '🇺🇦'], ['воля', '🕊️'], ['країна', '🗺️'], ['герой', '🦸'],
    ['вишиванка', '👕'], ['калинка', '🔴'], ['пісня', '🎵'], ['дім', '🏠'],
  ], 'Сьогодні свято нашої країни. Ми вдягли вишиванки і взяли прапор. '
      'На майдані співали пісню про волю, а калинка біля хати кивала червоними гронами. '
      'Ми вдома. Ми вільні. Ми разом.'),
];

class HolidaysScreen extends StatefulWidget {
  const HolidaysScreen({super.key});
  @override
  State<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends State<HolidaysScreen> {
  int? _open;
  String? _last;

  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final cols = gridColumns(context, compact: 2, medium: 3, expanded: 4);

    return Scaffold(
      appBar: AppBar(
        title: Text(_open == null ? 'Свята 🎄' : _packs[_open!].title),
        leading: _open == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _open = null),
              ),
      ),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 900,
          child: _open == null
              ? ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    for (var i = 0; i < _packs.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GestureDetector(
                          onTap: () => setState(() => _open = i),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _packs[i].color.withValues(alpha: 0.25),
                                  _packs[i].color.withValues(alpha: 0.08),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: _packs[i].color.withValues(alpha: 0.6), width: 2),
                            ),
                            child: Row(
                              children: [
                                Text(_packs[i].emoji, style: const TextStyle(fontSize: 48)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_packs[i].title,
                                          style: TextStyle(
                                              fontSize: 22, fontWeight: FontWeight.w900, color: ink)),
                                      const SizedBox(height: 4),
                                      Text('${_packs[i].words.length} слів + міні-казка',
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: ink.withValues(alpha: 0.65))),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, size: 32),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: cols,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                      children: [
                        for (final w in _packs[_open!].words)
                          GestureDetector(
                            onTap: () {
                              setState(() => _last = w[0]);
                              Speech.say(w[0]);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: _last == w[0]
                                    ? _packs[_open!].color.withValues(alpha: 0.25)
                                    : AppColors.paperOf(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: _last == w[0]
                                      ? _packs[_open!].color
                                      : ink.withValues(alpha: 0.12),
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(w[1], style: const TextStyle(fontSize: 40)),
                                  const SizedBox(height: 6),
                                  Text(w[0],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.w900, color: ink)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.paperOf(context),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _packs[_open!].color.withValues(alpha: 0.5), width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(_packs[_open!].emoji, style: const TextStyle(fontSize: 30)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text('Міні-казка',
                                    style: TextStyle(
                                        fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
                              ),
                              IconButton(
                                tooltip: 'Прослухати казку',
                                icon: const Icon(Icons.play_circle_fill_rounded, size: 34),
                                onPressed: () => Speech.say(_packs[_open!].tale, rate: 0.4),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(_packs[_open!].tale,
                              style: TextStyle(fontSize: 17, height: 1.55, color: ink)),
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
