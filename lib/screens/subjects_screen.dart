import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../utils.dart';
import '../../widgets/empty_state.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, int id, String name) async {
    final store = context.read<AppStore>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('„$name” törlése?'),
        content: const Text(
          'A tantárgyhoz tartozó határidők, ZH-k és órák is törlődnek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Mégse'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Törlés'),
          ),
        ],
      ),
    );
    if (ok == true) await store.removeSubject(id);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    if (store.subjects.isEmpty) {
      return const EmptyState(
        icon: Icons.menu_book_outlined,
        text: 'Még nincs tantárgy.\nKezdd itt: vedd fel az első tantárgyadat a + gombbal!',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: store.subjects.length,
      itemBuilder: (context, i) {
        final s = store.subjects[i];
        final open = store.assignments.where((a) => a.subjectId == s.id && !a.done).length;
        final exams = store.exams.where((e) => e.subjectId == s.id).length;
        return Card(
          child: ListTile(
            leading: CircleAvatar(backgroundColor: subjectColor(s)),
            title: Text(s.name),
            subtitle: Text('$open nyitott feladat · $exams ZH'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, s.id, s.name),
            ),
          ),
        );
      },
    );
  }
}