import 'package:material_ui/material_ui.dart';

class DateTimeInputRow extends StatelessWidget {
  const DateTimeInputRow({
    super.key,
    required this.dateText,
    required this.timeText,
    required this.onDatePressed,
    required this.onTimePressed,
    this.dateKey,
    this.timeKey,
    this.showTime = true,
    this.clearKey,
    this.onClear,
    this.clearTooltip,
  });

  final String dateText;
  final String timeText;
  final VoidCallback? onDatePressed;
  final VoidCallback? onTimePressed;
  final Key? dateKey;
  final Key? timeKey;
  final bool showTime;
  final Key? clearKey;
  final VoidCallback? onClear;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final inputStyle = TextButton.styleFrom(
      alignment: Alignment.centerLeft,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextButton(
            key: dateKey,
            style: inputStyle,
            onPressed: onDatePressed,
            child: Row(
              children: [
                Expanded(
                  child: Text(dateText, overflow: TextOverflow.ellipsis),
                ),
                if (onClear != null)
                  Tooltip(
                    message: clearTooltip ?? '日時をクリア',
                    child: GestureDetector(
                      key: clearKey,
                      onTap: onClear,
                      child: const SizedBox(
                        width: 24,
                        height: 24,
                        child: Icon(Icons.clear, size: 20),
                      ),
                    ),
                  ),
                const Icon(Icons.calendar_today, size: 20),
              ],
            ),
          ),
        ),
        if (showTime)
          Expanded(
            flex: 2,
            child: TextButton(
              key: timeKey,
              style: inputStyle,
              onPressed: onTimePressed,
              child: Text(timeText),
            ),
          ),
      ],
    );
  }
}
