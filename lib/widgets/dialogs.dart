import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_store.dart';
import '../utils.dart';

// ---------- közös űrlapelemek ----------

class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

List<DropdownMenuItem<int>> subjectItems(AppStore store) => [
      for (final s in store.subjects)
        DropdownMenuItem(value: s.id, child: Text(s.name)),
    ];

class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.event),
      label: Text(value == null ? label : fmtDateTime(value!)),
      onPressed: () async {
        final picked = await pickDateTime(context, value);
        if (picked != null) onChanged(picked);
      },
    );
  }
}

List<Widget> _actions(BuildContext context, VoidCallback onSave) => [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Mégse'),
      ),
      FilledButton(onPressed: onSave, child: const Text('Mentés')),
    ];

// ---------- tantárgy ----------

class AddSubjectDialog extends StatefulWidget {
  const AddSubjectDialog({super.key});

  @override
  State<AddSubjectDialog> createState() => _AddSubjectDialogState();
}

class _AddSubjectDialogState extends State<AddSubjectDialog> {
  final _name = TextEditingController();
  int _color = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    context.read<AppStore>().addSubject(name, _color);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Új tantárgy'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Tantárgy neve'),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < subjectColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _color = i),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: subjectColors[i],
                    child: _color == i
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: _actions(context, _save),
    );
  }
}

// ---------- házi feladat ----------

class AddAssignmentDialog extends StatefulWidget {
  const AddAssignmentDialog({super.key});

  @override
  State<AddAssignmentDialog> createState() => _AddAssignmentDialogState();
}

class _AddAssignmentDialogState extends State<AddAssignmentDialog> {
  final _title = TextEditingController();
  int? _subjectId;
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    _subjectId = context.read<AppStore>().subjects.first.id;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty || _subjectId == null || _deadline == null) return;
    context.read<AppStore>().addAssignment(
          subjectId: _subjectId!,
          title: title,
          deadline: _deadline!,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return AlertDialog(
      title: const Text('Új határidő'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Feladat megnevezése'),
            ),
            const SizedBox(height: 16),
            LabeledDropdown<int>(
              label: 'Tantárgy',
              value: _subjectId,
              items: subjectItems(store),
              onChanged: (v) => setState(() => _subjectId = v),
            ),
            const SizedBox(height: 12),
            DateTimeField(
              label: 'Határidő kiválasztása',
              value: _deadline,
              onChanged: (d) => setState(() => _deadline = d),
            ),
          ],
        ),
      ),
      actions: _actions(context, _save),
    );
  }
}

// ---------- ZH ----------

class AddExamDialog extends StatefulWidget {
  const AddExamDialog({super.key});

  @override
  State<AddExamDialog> createState() => _AddExamDialogState();
}

class _AddExamDialogState extends State<AddExamDialog> {
  static const _reminderOptions = [60, 180, 1440, 2880, 10080];

  final _title = TextEditingController(text: 'ZH');
  int? _subjectId;
  DateTime? _dateTime;
  int _reminder = 1440;

  @override
  void initState() {
    super.initState();
    _subjectId = context.read<AppStore>().subjects.first.id;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || _subjectId == null || _dateTime == null) return;
    final store = context.read<AppStore>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    final scheduled = await store.addExam(
      subjectId: _subjectId!,
      title: title,
      dateTime: _dateTime!,
      reminderMinutes: _reminder,
    );
    messenger.showSnackBar(SnackBar(
      content: Text(scheduled
          ? 'ZH mentve, az értesítés beütemezve.'
          : 'ZH mentve. Rendszerértesítés itt nem ütemezhető, '
              'de az alkalmazás megnyitva jelezni fog.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return AlertDialog(
      title: const Text('Új ZH'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Megnevezés (pl. 1. ZH)'),
            ),
            const SizedBox(height: 16),
            LabeledDropdown<int>(
              label: 'Tantárgy',
              value: _subjectId,
              items: subjectItems(store),
              onChanged: (v) => setState(() => _subjectId = v),
            ),
            const SizedBox(height: 12),
            DateTimeField(
              label: 'ZH időpontja',
              value: _dateTime,
              onChanged: (d) => setState(() => _dateTime = d),
            ),
            const SizedBox(height: 12),
            LabeledDropdown<int>(
              label: 'Értesítés ennyivel előtte',
              value: _reminder,
              items: [
                for (final m in _reminderOptions)
                  DropdownMenuItem(value: m, child: Text(fmtReminder(m))),
              ],
              onChanged: (v) => setState(() => _reminder = v ?? 1440),
            ),
          ],
        ),
      ),
      actions: _actions(context, _save),
    );
  }
}

// ---------- órarendi sáv ----------

class AddSlotDialog extends StatefulWidget {
  const AddSlotDialog({super.key});

  @override
  State<AddSlotDialog> createState() => _AddSlotDialogState();
}

class _AddSlotDialogState extends State<AddSlotDialog> {
  final _room = TextEditingController();
  int? _subjectId;
  int _weekday = 1;
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 15);
  TimeOfDay _end = const TimeOfDay(hour: 9, minute: 45);

  @override
  void initState() {
    super.initState();
    _subjectId = context.read<AppStore>().subjects.first.id;
  }

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pick(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  void _save() {
    if (_subjectId == null || _minutes(_end) <= _minutes(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A befejezésnek a kezdés után kell lennie.')),
      );
      return;
    }
    context.read<AppStore>().addSlot(
          subjectId: _subjectId!,
          weekday: _weekday,
          startMinutes: _minutes(_start),
          endMinutes: _minutes(_end),
          room: _room.text.trim(),
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    return AlertDialog(
      title: const Text('Új óra az órarendben'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LabeledDropdown<int>(
              label: 'Tantárgy',
              value: _subjectId,
              items: subjectItems(store),
              onChanged: (v) => setState(() => _subjectId = v),
            ),
            const SizedBox(height: 12),
            LabeledDropdown<int>(
              label: 'Nap',
              value: _weekday,
              items: [
                for (var i = 0; i < 7; i++)
                  DropdownMenuItem(value: i + 1, child: Text(weekdayNames[i])),
              ],
              onChanged: (v) => setState(() => _weekday = v ?? 1),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pick(true),
                    child: Text('Kezdés ${fmtMinutes(_minutes(_start))}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pick(false),
                    child: Text('Vége ${fmtMinutes(_minutes(_end))}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _room,
              decoration: const InputDecoration(labelText: 'Terem (opcionális)'),
            ),
          ],
        ),
      ),
      actions: _actions(context, _save),
    );
  }
}