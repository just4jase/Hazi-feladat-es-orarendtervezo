import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../utils.dart';
import '../../widgets/empty_state.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    if (store.slots.isEmpty) {
      return const EmptyState(
        icon: Icons.calendar_month_outlined,
        text: 'Az órarended még üres.\nAdd hozzá az első órát a + gombbal!',
      );
    }
    final today = DateTime.now().weekday;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      children: [
        for (var day = 1; day <= 7; day++)
          if (store.slotsForDay(day).isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
              child: Text(
                day == today ? '${weekdayNames[day - 1]} (ma)' : weekdayNames[day - 1],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: day == today ? Theme.of(context).colorScheme.primary : null,
                    ),
              ),
            ),
            for (final slot in store.slotsForDay(day))
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: subjectColor(store.subjectById(slot.subjectId)),
                    child: const Icon(Icons.schedule, color: Colors.white),
                  ),
                  title: Text(store.subjectName(slot.subjectId)),
                  subtitle: Text(
                    '${fmtMinutes(slot.startMinutes)}–${fmtMinutes(slot.endMinutes)}'
                    '${slot.room.isEmpty ? '' : ' · ${slot.room}'}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => store.removeSlot(slot.id),
                  ),
                ),
              ),
          ],
      ],
    );
  }
}