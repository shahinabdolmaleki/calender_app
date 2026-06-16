import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/utils/app_theme.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const EventCard({super.key, required this.event, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppTheme.categoryColor(event.category);
    final timeFormat = DateFormat('HH:mm');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 4, height: 48, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text('${timeFormat.format(event.startTime)}-${timeFormat.format(event.endTime)}',
                          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
                      const Spacer(),
                      if (event.recurrence != RecurrenceType.none)
                        Icon(Icons.repeat_rounded, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.4)),
                      if (event.remindMe)
                        Padding(padding: const EdgeInsets.only(left: 4),
                          child: Icon(Icons.notifications_none_rounded, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.4))),
                      if (onDelete != null)
                        GestureDetector(
                          onTap: onDelete,
                          child: Padding(padding: const EdgeInsets.only(left: 4),
                            child: Icon(Icons.more_vert, size: 16, color: theme.colorScheme.onSurface.withOpacity(0.4))),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(event.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (event.note != null && event.note!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(event.note!, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
