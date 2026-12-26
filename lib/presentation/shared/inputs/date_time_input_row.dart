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
    this.dateClearKey,
    this.onDateClear,
    this.dateClearTooltip,
  });

  final String dateText;
  final String timeText;
  final VoidCallback? onDatePressed;
  final VoidCallback? onTimePressed;
  final Key? dateKey;
  final Key? timeKey;
  final bool showTime;
  final Key? dateClearKey;
  final VoidCallback? onDateClear;
  final String? dateClearTooltip;

  @override
  Widget build(BuildContext context) {
    final inputStyle = TextButton.styleFrom(
      alignment: Alignment.centerLeft,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(dateText),
                    ),
                  ),
                  if (onDateClear != null)
                    IconButton(
                      key: dateClearKey,
                      tooltip: dateClearTooltip ?? '日付をクリア',
                      onPressed: onDateClear,
                      icon: const Icon(Icons.clear, size: 20),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(timeText),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
