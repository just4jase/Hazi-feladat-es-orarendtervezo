import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_store.dart';
import '../utils.dart';
import '../widgets/dialogs.dart';
import 'assignments_screen.dart';
import 'exams_screen.dart';
import 'subjects_screen.dart';
import 'timetable_screen.dart';

/// Alsó navigációs sáv négy fülvel + egy közös "+" gomb, amely mindig az
/// aktuális fül elemét veszi fel.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _titles = ['Határidők', 'ZH-k', 'Órarend', 'Tantárgyak'];

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Alkalmazáson belüli emlékeztető: ez dolgozik weben, ahol nincs
    // rendszerértesítés, Androidon pedig előtérben kiegészíti azt.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _checkReminders());
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkReminders());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _checkReminders() {
    if (!mounted) return;
    final store = context.read<AppStore>();
    final messenger = ScaffoldMessenger.of(context);
    for (final e in store.takeDueExams(DateTime.now())) {
      messenger.showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 10),
        content: Text(
          'Közelgő ZH: ${store.subjectName(e.subjectId)} – ${e.title} '
          '(${fmtDateTime(e.dateTime)})',
        ),
      ));
    }
  }

  Future<void> _onAdd() async {
    final store = context.read<AppStore>();
    if (_index != 3 && store.subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Először vegyél fel egy tantárgyat!')),
      );
      setState(() => _index = 3);
      return;
    }
    final Widget dialog = switch (_index) {
      0 => const AddAssignmentDialog(),
      1 => const AddExamDialog(),
      2 => const AddSlotDialog(),
      _ => const AddSubjectDialog(),
    };
    await showDialog<void>(context: context, builder: (_) => dialog);
  }

  Future<void> _testNotification() async {
    final store = context.read<AppStore>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await store.notifications.showTest();
    messenger.showSnackBar(SnackBar(
      content: Text(ok
          ? 'Próbaértesítés elküldve.'
          : 'Rendszerértesítés csak Androidon érhető el; '
              'böngészőben az alkalmazáson belüli jelzés működik.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          if (_index == 1)
            IconButton(
              tooltip: 'Próbaértesítés',
              icon: const Icon(Icons.notifications_active_outlined),
              onPressed: _testNotification,
            ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          AssignmentsScreen(),
          ExamsScreen(),
          TimetableScreen(),
          SubjectsScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAdd,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Határidők'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'ZH-k'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Órarend'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Tantárgyak'),
        ],
      ),
    );
  }
}