import 'package:flutter/material.dart';

import '../speech.dart';
import '../theme.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});
  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  bool _testing = false;

  Future<void> _test() async {
    if (_testing) return;
    setState(() => _testing = true);
    await Speech.say('Привіт! Це український голос. Ми вчимося читати по складах.', rate: Speech.rate.value);
    if (mounted) setState(() => _testing = false);
  }

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Голос 🔊')),
      body: SafeArea(
        child: ValueListenableBuilder<List<TtsVoice>>(
          valueListenable: Speech.voices,
          builder: (context, voices, _) {
            return ValueListenableBuilder<bool>(
              valueListenable: Speech.muted,
              builder: (context, muted, _) {
                return ValueListenableBuilder<double>(
                  valueListenable: Speech.rate,
                  builder: (context, rate, _) {
                    return ValueListenableBuilder<double>(
                      valueListenable: Speech.pitch,
                      builder: (context, pitch, _) {
                        return ValueListenableBuilder<TtsVoice?>(
                          valueListenable: Speech.selected,
                          builder: (context, sel, _) {
                            final uk = voices.where((v) => v.isUk).toList();
                            final other = voices.where((v) => !v.isUk).toList();
                            return ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: (Speech.ukAvailable ? AppColors.teal : AppColors.coral)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Speech.ukAvailable ? AppColors.teal : AppColors.coral,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        Speech.ukAvailable
                                            ? '✅ Український голос знайдено'
                                            : '⚠️ Український голос не знайдено',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                          color: ink,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(Speech.platformHelp,
                                          style: TextStyle(fontSize: 13, color: ink.withValues(alpha: 0.8))),
                                      ValueListenableBuilder<int>(
                                        valueListenable: Speech.bundledClips,
                                        builder: (context, clips, _) => clips == 0
                                            ? const SizedBox.shrink()
                                            : Padding(
                                                padding: const EdgeInsets.only(top: 6),
                                                child: Text(
                                                  '💾 Записаних нейронних фраз і слів: $clips',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w700,
                                                      color: ink.withValues(alpha: 0.75)),
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SwitchListTile(
                                  value: !muted,
                                  onChanged: (v) => Speech.setMuted(!v),
                                  title: Text('Озвучка увімкнена',
                                      style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
                                  subtitle: Text(muted ? 'Звук вимкнено одним тапом' : 'Натисніть, щоб вимкнути весь звук'),
                                  activeColor: AppColors.teal,
                                ),
                                ListTile(
                                  title: Text('Швидкість: ${rate.toStringAsFixed(2)}',
                                      style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
                                  subtitle: Slider(
                                    value: rate,
                                    min: 0.2,
                                    max: 0.8,
                                    divisions: 12,
                                    activeColor: AppColors.coral,
                                    onChanged: (v) => Speech.setRate(v),
                                  ),
                                ),
                                ListTile(
                                  title: Text('Тон: ${pitch.toStringAsFixed(2)}',
                                      style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
                                  subtitle: Slider(
                                    value: pitch,
                                    min: 0.8,
                                    max: 1.4,
                                    divisions: 12,
                                    activeColor: AppColors.grape,
                                    onChanged: (v) => Speech.setPitch(v),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  child: FilledButton.icon(
                                    onPressed: _testing ? null : _test,
                                    icon: Icon(_testing ? Icons.hourglass_top : Icons.volume_up_rounded),
                                    label: Text(_testing ? 'Говорю…' : 'Перевірити голос'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('Голоси (${voices.length})',
                                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: ink)),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => Speech.refreshVoices(),
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('Оновити'),
                                    ),
                                  ],
                                ),
                                if (uk.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text('Немає українських голосів на цьому пристрої.',
                                        style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.w700)),
                                  ),
                                for (final v in uk) _voiceTile(v, sel, ink),
                                if (other.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12, left: 4),
                                    child: Text('Інші мови',
                                        style: TextStyle(fontWeight: FontWeight.w800, color: ink.withValues(alpha: 0.6))),
                                  ),
                                  for (final v in other.take(12)) _voiceTile(v, sel, ink),
                                ],
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _voiceTile(TtsVoice v, TtsVoice? sel, Color ink) {
    final active = sel?.name == v.name;
    return RadioListTile<String>(
      value: v.name,
      groupValue: sel?.name,
      onChanged: (_) => Speech.chooseVoice(v),
      activeColor: AppColors.teal,
      title: Text(v.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w700, color: ink, fontSize: 14)),
      subtitle: Text('${v.locale.isEmpty ? "—" : v.locale} · ${v.qualityTag}',
          style: TextStyle(fontSize: 12, color: ink.withValues(alpha: 0.6))),
      secondary: active
          ? const Icon(Icons.check_circle_rounded, color: AppColors.teal)
          : const Icon(Icons.circle_outlined, color: Colors.grey),
    );
  }
}
