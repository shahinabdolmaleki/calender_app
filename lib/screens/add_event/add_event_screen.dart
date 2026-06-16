import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:calender_io/blocs/event/add_event_bloc.dart';
import 'package:calender_io/models/event.dart';
import 'package:calender_io/utils/app_theme.dart';
import 'package:calender_io/widgets/category_chip.dart';

class AddEventScreen extends StatelessWidget {
  const AddEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddEventBloc(),
      child: const _AddEventView(),
    );
  }
}

class _AddEventView extends StatefulWidget {
  const _AddEventView();
  @override
  State<_AddEventView> createState() => _AddEventViewState();
}

class _AddEventViewState extends State<_AddEventView> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Event'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
      ),
      body: BlocBuilder<AddEventBloc, AddEventState>(
        builder: (ctx, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Event name *', theme),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  onChanged: (v) => ctx.read<AddEventBloc>().add(UpdateEventField(title: v)),
                  decoration: const InputDecoration(hintText: 'Event name'),
                ),
                const SizedBox(height: 16),

                _label('Note', theme),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  onChanged: (v) => ctx.read<AddEventBloc>().add(UpdateEventField(note: v)),
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Type a note here...'),
                ),
                const SizedBox(height: 16),

                _label('Date', theme),
                const SizedBox(height: 8),
                _DateField(date: state.date, onTap: () async {
                  final picked = await showDatePicker(
                    context: context, initialDate: state.date,
                    firstDate: DateTime(2020), lastDate: DateTime(2030),
                    builder: (ctx, child) => Theme(
                      data: theme.copyWith(colorScheme: theme.colorScheme.copyWith(primary: AppTheme.primaryPurple)),
                      child: child!,
                    ),
                  );
                  if (picked != null && ctx.mounted) ctx.read<AddEventBloc>().add(UpdateEventField(date: picked));
                }),
                const SizedBox(height: 16),

                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('Start time', theme),
                    const SizedBox(height: 8),
                    _TimeField(time: state.startTime, onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(state.startTime));
                      if (picked != null && ctx.mounted) {
                        final dt = DateTime(state.startTime.year, state.startTime.month, state.startTime.day, picked.hour, picked.minute);
                        ctx.read<AddEventBloc>().add(UpdateEventField(startTime: dt));
                      }
                    }),
                  ])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('End time', theme),
                    const SizedBox(height: 8),
                    _TimeField(time: state.endTime, onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(state.endTime));
                      if (picked != null && ctx.mounted) {
                        final dt = DateTime(state.endTime.year, state.endTime.month, state.endTime.day, picked.hour, picked.minute);
                        ctx.read<AddEventBloc>().add(UpdateEventField(endTime: dt));
                      }
                    }),
                  ])),
                ]),
                const SizedBox(height: 16),

                Row(children: [
                  Text('Remind me', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
                  const Spacer(),
                  Switch(value: state.remindMe, onChanged: (v) => ctx.read<AddEventBloc>().add(UpdateEventField(remindMe: v)), activeColor: AppTheme.primaryPurple),
                ]),
                const SizedBox(height: 16),

                _label('Recurrence', theme),
                const SizedBox(height: 8),
                _RecurrenceSelector(
                  selected: state.recurrence,
                  onChanged: (r) => ctx.read<AddEventBloc>().add(UpdateEventField(recurrence: r)),
                ),
                if (state.recurrence != RecurrenceType.none) ...[
                  const SizedBox(height: 12),
                  _label('Repeat until', theme),
                  const SizedBox(height: 8),
                  _DateField(date: state.recurrenceEndDate ?? state.date.add(const Duration(days: 30)), onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: state.recurrenceEndDate ?? state.date.add(const Duration(days: 30)),
                      firstDate: state.date, lastDate: DateTime(2030),
                    );
                    if (picked != null && ctx.mounted) ctx.read<AddEventBloc>().add(UpdateEventField(recurrenceEndDate: picked));
                  }),
                ],
                const SizedBox(height: 16),

                _label('Select Category', theme),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: EventCategory.values.map((cat) => CategoryChip(
                    category: cat,
                    selected: state.category == cat,
                    onTap: () => ctx.read<AddEventBloc>().add(UpdateEventField(category: cat)),
                  )).toList(),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: state.title.isEmpty ? null : () => _submit(context, state),
                  child: const Text('Create Event'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _submit(BuildContext context, AddEventState state) {
    final event = Event(
      id: const Uuid().v4(),
      title: state.title,
      note: state.note.isEmpty ? null : state.note,
      date: state.date,
      startTime: state.startTime,
      endTime: state.endTime,
      category: state.category,
      remindMe: state.remindMe,
      recurrence: state.recurrence,
      recurrenceEndDate: state.recurrenceEndDate,
    );
    Navigator.pop(context, event);
  }

  Widget _label(String text, ThemeData theme) => Text(text,
    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface.withOpacity(0.7)));
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;
  const _DateField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.inputDecorationTheme.fillColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Row(children: [
          Text(DateFormat('MMM d, yyyy').format(date), style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface)),
          const Spacer(),
          Icon(Icons.calendar_today_outlined, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.4)),
        ]),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  final DateTime time;
  final VoidCallback onTap;
  const _TimeField({required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.inputDecorationTheme.fillColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Row(children: [
          Text(DateFormat('HH:mm').format(time), style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface)),
          const Spacer(),
          Icon(Icons.access_time_rounded, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.4)),
        ]),
      ),
    );
  }
}

class _RecurrenceSelector extends StatelessWidget {
  final RecurrenceType selected;
  final ValueChanged<RecurrenceType> onChanged;
  const _RecurrenceSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: RecurrenceType.values.map((r) {
        final isSelected = r == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryPurple : theme.cardTheme.color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isSelected ? AppTheme.primaryPurple : theme.colorScheme.outline),
              ),
              child: Text(_label(r), textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : theme.colorScheme.onSurface.withOpacity(0.6))),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _label(RecurrenceType r) {
    switch (r) {
      case RecurrenceType.none:    return 'None';
      case RecurrenceType.daily:   return 'Daily';
      case RecurrenceType.weekly:  return 'Weekly';
      case RecurrenceType.monthly: return 'Monthly';
    }
  }
}
