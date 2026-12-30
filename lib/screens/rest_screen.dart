import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../speech.dart';
import '../theme.dart';

/// Фази дихання: тривалість у мілісекундах і підказка.
const _phases = <(String, int)>[
  ('Вдихни носиком…', 4000),
  ('Тримай повітря…', 2000),
  ('Видихни повільно…', 6000),
];

const _stretchTips = <String, (String, String)>{
  'Оченята': ('🌳', 'Знайди у вікні найдалекуше дерево й подивись на нього 20 секунд.'),
  'Плеченята': ('🙆', 'Підніми плечі до вушок — і відпусти вниз, як дві важкі торбинки.'),
  'Рученята': ('👐', 'Розітгни пальці якомога ширше, потім стисни в кулачок.'),
  'Спинка': ('🦉', 'Випрямся, як совеня на гілці: крила в боки, голівка вгору.'),
};

/// «Хвилинка спокою» — м'яка перерва після довгого читання.
class RestScreen extends StatefulWidget {
  const RestScreen({super.key});

  @override
  State<RestScreen> createState() => _RestScreenState();
}

class _RestScreenState extends State<RestScreen> {
  Timer? _timer;
  int _phase = 0;
  int _cycle = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _timer?.cancel();
    Speech.stop();
    super.dispose();
  }

  void _run() {
    final s = context.read<AppSettings>();
    Speech.say(_phases[_phase].$1, rate: 0.32);
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: _phases[_phase].$2), () {
      if (!mounted) return;
      var next = _phase + 1;
      var cycle = _cycle;
      if (next >= _phases.length) {
        next = 0;
        cycle++;
      }
      setState(() {
        _phase = next;
        _cycle = cycle;
        _done = cycle >= 4;
      });
      if (!_done) _run();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tip = _stretchTips.entries.toList()[_cycle % _stretchTips.length];
    return Scaffold(
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 620,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            children: [
              Text(_done ? 'Готово! 🌼' : 'Хвилинка спокою 🌿',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                _done
                    ? 'Совеня бачить, що ти відпочив. Оченята теплі й спокійні.'
                    : 'Тримай паузу, дихай разом із совеням — і далі читатимеш легше.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15,
                    color: AppColors.inkOf(context).withValues(alpha: 0.78)),
              ),
              const SizedBox(height: 26),
              Center(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: _phases[_phase].$2),
                  curve: Curves.easeInOut,
                  width: _breathSize(),
                  height: _breathSize(),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      AppColors.teal.withValues(alpha: 0.55),
                      AppColors.sky.withValues(alpha: 0.18),
                    ]),
                  ),
                  child: Center(
                    child: Text(_done ? '🌙' : '🦉',
                        style: TextStyle(fontSize: _done ? 60 : 46)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(_done ? 'Тиша' : _phases[_phase].$1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _cycle || _done
                            ? AppColors.teal
                            : AppColors.ink.withValues(alpha: 0.14),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.coral.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.value.$1, style: const TextStyle(fontSize: 30)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tip.key,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(tip.value.$2,
                              style: const TextStyle(fontSize: 14, height: 1.35)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () async {
                  await context.read<AppSettings>().finishRest();
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.check_rounded),
                label: Text(_done ? 'Пограймо далі' : 'Я вже відпочив'),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () {
                    context.read<AppSettings>().snoozeRest();
                    Navigator.pop(context);
                  },
                  child: const Text('Нагадати пізніше'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _breathSize() {
    if (_done) return 150;
    return switch (_phase) {
      0 => 210.0,
      1 => 210.0,
      _ => 130.0,
    };
  }
}
