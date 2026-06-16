import 'package:flutter/material.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/utils/app_theme.dart';

class CategoryChip extends StatelessWidget {
  final EventCategory category;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({super.key, required this.category, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.categoryColor(category);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: selected ? Colors.white : color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(_label(category), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: selected ? Colors.white : color)),
          ],
        ),
      ),
    );
  }

  String _label(EventCategory c) {
    switch (c) {
      case EventCategory.brainstorm: return 'Brainstorm';
      case EventCategory.design:     return 'Design';
      case EventCategory.workout:    return 'Workout';
      case EventCategory.personal:   return 'Personal';
      case EventCategory.work:       return 'Work';
      case EventCategory.other:      return 'Other';
    }
  }
}
