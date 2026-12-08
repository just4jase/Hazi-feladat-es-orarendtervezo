import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../utils.dart';
import '../../widgets/empty_state.dart';

class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.sortedExams;
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.school_outlined,
        text: 'Nincs közelgő ZH.\nVegyél fel egyet a + gombbal, és értesítést kapsz róla!',
      );
    }
    final now = DateTime.now();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final e = items[i];
        final subject = store.subjectById(e.subjectId);
        final past = e.dateTime.isBefore(now);
        return Dismissible(
          key: ValueKey('exam-${e.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => store.removeExam(e.id),
          child: Card(
            child: ListTile(
              isThreeLine: true,
              leading: CircleAvatar(
                backgroundColor: subjectColor(subject),
                child: const Icon(Icons.school, color: Colors.white),
              ),
              title: Text('${subject?.name ?? '—'} – ${e.title}'),
              subtitle: Text(
                '${fmtDateTime(e.dateTime)}\n'
                'Értesítés: ${fmtReminder(e.reminderMinutes)} előtt',
              ),
              trailing: Text(
                past ? 'lezajlott' : fmtRemaining(e.dateTime, now),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      },
    );
  }
}