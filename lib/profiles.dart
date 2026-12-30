import 'dart:convert';
import 'dart:ui';

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdMs,
  });

  final String id;
  final String name;
  final String emoji;
  final int createdMs;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'created': createdMs,
      };

  static ChildProfile fromMap(Map<String, dynamic> m) => ChildProfile(
        id: (m['id'] ?? '1').toString(),
        name: (m['name'] ?? 'Маля').toString(),
        emoji: (m['emoji'] ?? '🧒').toString(),
        createdMs: (m['created'] as num?)?.toInt() ?? 0,
      );
}

const profileEmojis = ['🧒', '👧', '👦', '🧑', '👶', '🦊', '🐰', '🐼', '🦉', '🐥'];
const profileColors = [
  Color(0xFFFF7A59),
  Color(0xFF12A594),
  Color(0xFF9B5DE5),
  Color(0xFF4EA8DE),
  Color(0xFFFFA94D),
  Color(0xFF20C997),
  Color(0xFF5C6BC0),
  Color(0xFFE64980),
];

Color profileColor(String id) =>
    profileColors[(int.tryParse(id) ?? 1) % profileColors.length];

String encodeProfiles(List<ChildProfile> list) =>
    jsonEncode(list.map((p) => p.toMap()).toList());

List<ChildProfile> decodeProfiles(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(ChildProfile.fromMap)
        .toList();
  } catch (_) {
    return const [];
  }
}
