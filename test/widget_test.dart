import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/theme.dart';
import 'package:taskflow/features/auth/presentation/onboarding_screen.dart';
import 'package:taskflow/features/tasks/domain/task_model.dart';
import 'package:taskflow/features/tasks/presentation/task_providers.dart';

void main() {
  testWidgets('OnboardingScreen displays headline and action button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const OnboardingScreen(),
      ),
    );

    expect(find.text('Get things done.'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
  });

  test('applyTaskFiltersAndSort filters by priority, status, and title', () {
    final baseDate = DateTime(2026, 5, 1, 9);
    final tasks = [
      TaskModel(
        id: '1',
        title: 'Deliver package',
        description: '',
        dueDate: baseDate.add(const Duration(days: 2)),
        priority: TaskPriority.high,
        completed: false,
        createdAt: baseDate,
      ),
      TaskModel(
        id: '2',
        title: 'Buy fuel',
        description: '',
        dueDate: baseDate,
        priority: TaskPriority.low,
        completed: true,
        createdAt: baseDate,
      ),
      TaskModel(
        id: '3',
        title: 'Deliver lunch',
        description: '',
        dueDate: baseDate.add(const Duration(days: 1)),
        priority: TaskPriority.high,
        completed: false,
        createdAt: baseDate,
      ),
    ];

    final filtered = applyTaskFiltersAndSort(
      tasks,
      const TaskFilterState(
        priority: TaskPriorityFilter.high,
        status: TaskStatusFilter.incomplete,
        searchQuery: 'deliver',
      ),
    );

    expect(filtered.map((t) => t.id).toList(), ['3', '1']);
  });

  test('groupTasksBySection groups into Today, Tomorrow, and This week', () {
    final now = DateTime(2026, 5, 1, 10);
    final tasks = [
      TaskModel(
        id: 'today',
        title: 'Today task',
        description: '',
        dueDate: DateTime(2026, 5, 1),
        priority: TaskPriority.medium,
        completed: false,
        createdAt: now,
      ),
      TaskModel(
        id: 'tomorrow',
        title: 'Tomorrow task',
        description: '',
        dueDate: DateTime(2026, 5, 2),
        priority: TaskPriority.low,
        completed: false,
        createdAt: now,
      ),
      TaskModel(
        id: 'week',
        title: 'This week task',
        description: '',
        dueDate: DateTime(2026, 5, 5),
        priority: TaskPriority.high,
        completed: false,
        createdAt: now,
      ),
    ];

    final sections = groupTasksBySection(tasks, now: now);
    expect(
      sections.map((s) => s.title).toList(),
      ['Today', 'Tomorrow', 'This week'],
    );
  });
}
