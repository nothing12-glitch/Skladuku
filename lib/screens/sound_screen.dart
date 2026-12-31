import 'package:flutter/material.dart';

import '../lullaby.dart';
import '../responsive.dart';
import '../speech.dart';
import '../theme.dart';

class _Hero {
  const _Hero(this.emoji, this.name, this.pitch, this.line, [this.voice = 'polina']);
  final String emoji;
  final String name;
  final double pitch;
  final String line;
  final String voice;
}

const _heroes = <_Hero>[
  _Hero('🦉', 'Совеня', 1.2, 'Привіт! Я совеня. Читаємо разом?'),
  _Hero('🌙', 'Місяць', 0.9, 'Добрий вечір. Я світитиму тобі у снах.', 'ostap'),
  _Hero('🐝', 'Бджілка', 1.3, 'Дж-дж-дж! Я принесла солодкий мед.'),
  _Hero('🐰', 'Зайчик', 1.15, 'Стриб-стриб! Знайди мою літеру!'),
  _Hero('👩', 'Мама', 1.05, 'Спи, моє сонечко. Я поруч.'),
  _Hero('🌬️', 'Вітер', 0.9, 'Ш-ш-ш… я підхоплю твій листочок.', 'ostap'),
];

class SoundScreen extends StatefulWidget {
  const SoundScreen({super.key});
  @override
  State<SoundScreen> createState() => _SoundScreenState();
}

class _SoundScreenState extends State<SoundScreen> {
  @override
  void dispose() {
    Speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    final cols = gridColumns(context, compact: 1, medium: 2, expanded: 3);
    return Scaffold(
      appBar: AppBar(title: const Text('Голоси героїв 🎭')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 900,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.grape.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.grape.withValues(alpha: 0.4), width: 2),
                ),
                child: Row(
                  children: [
                    const Text('🎭', style: TextStyle(fontSize: 40)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Кожен герой має свій голос: сова низько, бджілка високо. '
                        'Тапни героя — почуєш його репліку.',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: [
                  for (final h in _heroes)
                    GestureDetector(
                      onTap: () => Speech.say(h.line, pitch: h.pitch, rate: 0.4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.paperOf(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: ink.withValues(alpha: 0.12), width: 2),
                        ),
                        child: Row(
                          children: [
                            Text(h.emoji, style: const TextStyle(fontSize: 36)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.name,
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
                                  Text(h.pitch > 1.1 ? 'високий голос' : (h.pitch < 1.0 ? 'низький голос' : 'теплий голос'),
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink.withValues(alpha: 0.6))),
                                ],
                              ),
                            ),
                            const Icon(Icons.play_circle_fill_rounded, size: 30, color: AppColors.grape),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              ValueListenableBuilder<bool>(
                valueListenable: Lullaby.playing,
                builder: (context, on, _) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: on ? AppColors.sky.withValues(alpha: 0.15) : AppColors.paperOf(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: on ? AppColors.sky : ink.withValues(alpha: 0.12), width: 2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('🎵', style: TextStyle(fontSize: 34)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Колискова-фон',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
                                Text('Тиха мелодія під час читання казок. Грає по колу, офлайн.',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink.withValues(alpha: 0.6))),
                              ],
                            ),
                          ),
                          Switch(value: on, onChanged: (_) => Lullaby.instance.toggle()),
                        ],
                      ),
                      if (on) ...[
                        const SizedBox(height: 8),
                        ValueListenableBuilder<double>(
                          valueListenable: Lullaby.volume,
                          builder: (context, vol, _) => Row(
                            children: [
                              const Icon(Icons.volume_down_rounded, size: 20),
                              Expanded(
                                child: Slider(
                                  value: vol,
                                  min: 0.05,
                                  max: 0.6,
                                  onChanged: (v) => Lullaby.instance.setVolume(v),
                                ),
                              ),
                              const Icon(Icons.volume_up_rounded, size: 20),
                            ],
                          ),
                        ),
                      ],
                    ],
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
