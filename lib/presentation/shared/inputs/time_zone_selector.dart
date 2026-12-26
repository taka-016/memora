import 'package:material_ui/material_ui.dart';

class TimeZoneSelector extends StatelessWidget {
  const TimeZoneSelector({
    super.key,
    required this.label,
    required this.zone,
    required this.deviceZone,
    required this.onChanged,
  });

  final String label;
  final String? zone;
  final String? deviceZone;
  final ValueChanged<String>? onChanged;

  static const _cities = {
    'Asia/Tokyo': '東京',
    'Pacific/Honolulu': 'ホノルル',
    'America/Los_Angeles': 'ロサンゼルス',
    'America/Denver': 'デンバー',
    'America/Chicago': 'シカゴ',
    'America/New_York': 'ニューヨーク',
    'America/Sao_Paulo': 'サンパウロ',
    'Europe/London': 'ロンドン',
    'Europe/Paris': 'パリ',
    'Europe/Berlin': 'ベルリン',
    'Europe/Rome': 'ローマ',
    'Europe/Istanbul': 'イスタンブール',
    'Asia/Dubai': 'ドバイ',
    'Asia/Kolkata': 'ニューデリー',
    'Asia/Bangkok': 'バンコク',
    'Asia/Singapore': 'シンガポール',
    'Asia/Hong_Kong': '香港',
    'Asia/Shanghai': '上海',
    'Asia/Taipei': '台北',
    'Asia/Seoul': 'ソウル',
    'Pacific/Guam': 'グアム',
    'Australia/Sydney': 'シドニー',
    'Pacific/Auckland': 'オークランド',
    'UTC': 'UTC',
  };

  Future<void> _select(BuildContext context) async {
    final zones = {
      if (deviceZone != null) deviceZone!,
      if (zone != null) zone!,
      ..._cities.keys,
    };
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(label),
        children: [
          for (final id in zones)
            ListTile(
              title: Text(_cities[id] ?? id),
              subtitle: id == deviceZone ? const Text('端末のタイムゾーン') : null,
              selected: id == zone,
              trailing: id == zone ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, id),
            ),
        ],
      ),
    );
    if (context.mounted && selected != null && selected != zone) {
      onChanged?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.public, size: 18),
      const SizedBox(width: 8),
      Flexible(child: Text(_cities[zone] ?? zone ?? '端末のタイムゾーン')),
      IconButton(
        tooltip: '$labelを編集',
        icon: const Icon(Icons.edit_outlined, size: 18),
        onPressed: onChanged == null ? null : () => _select(context),
      ),
    ],
  );
}
