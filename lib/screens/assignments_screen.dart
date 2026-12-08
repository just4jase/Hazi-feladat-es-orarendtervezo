import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../utils.dart';
import '../../widgets/empty_state.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.sortedAssignments;
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.assignment_outlined,
        text: 'Még nincs határidő.\nVegyél fel egyet a + gombbal!',
      );
    }
    final now = DateTime.now();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final a = items[i];
        final subject = store.subjectById(a.subjectId);
        final color = subjectColor(subject);
        final overdue = !a.done && a.deadline.isBefore(now);
        return Dismissible(
          key: ValueKey('assignment-${a.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => store.removeAssignment(a.id),
          child: Card(
            child: ListTile(
              leading: Checkbox(
                value: a.done,
                activeColor: color,
                side: BorderSide(color: color, width: 2),
                onChanged: (_) => store.toggleAssignment(a.id),
              ),
              title: Text(
                a.title,
                style: TextStyle(
                  decoration: a.done ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text('${subject?.name ?? '—'} · ${fmtDateTime(a.deadline)}'),
              trailing: Text(
                a.done ? 'kész' : fmtRemaining(a.deadline, now),
                style: TextStyle(
                  color: overdue ? Colors.red : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}