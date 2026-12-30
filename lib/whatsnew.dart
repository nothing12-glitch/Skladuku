import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'responsive.dart';
import 'settings.dart';
import 'theme.dart';
import 'version.dart';

class _News {
  const _News(this.emoji, this.title, this.body);
  final String emoji, title, body;
}

const _v180 = <_News>[
  _News('🧒', 'Кілька дітей — один застосунок',
      'Додай у профілі ім\'я та улюблену тваринку: зірочки, серійка, досягнення й темп читання '
      'тепер зберігаються окремо для кожної дитини. Перемкнути — одним топном на аватарку вгорі.'),
  _News('📖', 'Читалка',
      '24 поступові тексти чотирьох рівнів: від «Крихт» із п\'яти коротких речень '
      'до «Вершиків». Кожне слово сова вимовить, текст можна показати складами, '
      'а наприкінці — питання на розуміння та виміряний темп читання.'),
  _News('🎒', 'Набори слів',
      '128 слів у 8 наборах — і 106 з них нові поруч із основним словником: '
      'Тварини, Їжа, Дім, Природа, Транспорт, Тіло, Сім\'я, Одяг. '
      'Топни — сова скаже, «Пройдься набором» — прочитає всі слова по черзі.'),
  _News('🎯', 'Щоденна мета',
      'Обери, скільки слів дитина читає на день, і стеж за кільцем на головному екрані. '
      'Графік за 7 днів — у батьківській статистиці.'),
  _News('💾', 'Резервна копія прогресу',
      'Код із «Батьківської статистики» можна перенести на інший пристрій або навпаки — '
      'вставити й відновити зірки, казки та набори.'),
  _News('🏅', 'Нові відзнаки',
      'П\'ятнадцять нових досягнень за читалку, темп читання, набори слів і спільні вечори. '
      'Свіжі позначаються червоною крапкою на тарету.'),
];

const _v190 = <_News>[
  _News('🔁', 'Повторювач',
      'Сова пам’ятає кожне слово, яке ти вже читав, і повертає його: спершу завтра, потім '
      'через два, чотири, вісім, шістнадцять і тридцять днів. Одне коло — вісім карток, три '
      'варіанти складів і озвучена відповідь. За помилку слова не караються: воно просто '
      'повториться швидше.'),
  _News('💛', 'Мої набори',
      'Додай слова вашої родини: імена, клички, улюблені страви. До дванадцяти наборів по '
      'сорок слів, кожне — із емоджі бажано. Нові слова одразу потрапляють у Читалку '
      'складів, у гру «Що зникло?» і в Повторювач.'),
  _News('👀', 'Що зникло?',
      'Сова показує кілька карток, читає їх уголос — і одне слово ховається. Знайди, якого '
      'не стало. Від третього та шостого раунду карток стає більше, тож доведеться слухати '
      'уважніше.'),
  _News('🌿', 'Хвилинка спокою',
      'Вмикаєш у налаштуваннях ліміт від 15 до 45 хвилин — і після нього совеня пропонує '
      'чотири спокійні вдихи-видихи, підказку для оченят і розминку для плечей. Нічого не '
      'блокується: нагадування можна відкласти.'),
  _News('🕊️', 'Спокійний режим',
      'Без пружних зменшень карток, хвильових переходів екранів і святкових звуків перемог — '
      'для тих, кому гучні радощі заважають зосередитися.'),
  _News('📚', 'Більше вмісту',
      'Два нові набори слів — Пори року та Іграшки (разом 160), вісім нових текстів у '
      'Читалці (їх тепер 32), дванадцять загадок, вісім скоромовок і три історії на ніч.'),
  _News('🏅', 'Нові відзнаки',
      'Чотирнадцять нових: за перше повторення, сто відповідей, «міцні» слова, свої набори '
      'та перші хвилинки спокою. Разом уже 65 відзнак.'),
];


/// Список змін поточної версії: нову версію додавай сюди.
List<_News> get _newsForCurrentVersion =>
    switch (kAppVersion) {
      '1.9.0' => _v190,
      _ => _v180,
    };

/// Показує «Що нового» при першому запуску після оновлення.
Future<void> maybeShowWhatsNew(BuildContext context) async {
  final s = context.read<AppSettings>();
  if (s.seenVersion == kAppVersion) return;
  await showWhatsNew(context);
  s.seenVersion = kAppVersion;
}

Future<void> showWhatsNew(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => AdaptiveWidth(
      maxWidth: 640,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
        children: [
          Row(
            children: [
              const Text('🦉', style: TextStyle(fontSize: 38)),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Складуки $kAppVersion',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Що з\'явилося цього разу',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkOf(sheetContext).withValues(alpha: 0.7))),
          const SizedBox(height: 16),
          for (final n in _newsForCurrentVersion)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(sheetContext)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.coral.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text(n.body, style: const TextStyle(fontSize: 14, height: 1.35)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: const Text('Почнемо! 🚀'),
          ),
        ],
      ),
    ),
  );
}
