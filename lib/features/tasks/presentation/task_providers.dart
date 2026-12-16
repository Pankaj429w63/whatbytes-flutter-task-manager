import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/task_repository.dart';
import '../domain/task_model.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.watch(firestoreProvider));
});

/// Real-time stream of the signed-in user's tasks from Firestore.
final rawTasksProvider = StreamProvider<List<TaskModel>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return Stream.value(const <TaskModel>[]);
  }
  return ref.watch(taskRepositoryProvider).watchTasks(user.uid);
});

/// Holds the active priority, completion status, and search query filters.
class TaskFilterState {
  const TaskFilterState({
    this.priority = TaskPriorityFilter.all,
    this.status = TaskStatusFilter.all,
    this.searchQuery = '',
  });

  final TaskPriorityFilter priority;
  final TaskStatusFilter status;
  final String searchQuery;

  bool get hasActiveFilters =>
      priority != TaskPriorityFilter.all ||
      status != TaskStatusFilter.all ||
      searchQuery.trim().isNotEmpty;

  TaskFilterState copyWith({
    TaskPriorityFilter? priority,
    TaskStatusFilter? status,
    String? searchQuery,
  }) {
    return TaskFilterState(
      priority: priority ?? this.priority,
      status: status ?? this.status,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilterState>(
  TaskFilterNotifier.new,
);

class TaskFilterNotifier extends Notifier<TaskFilterState> {
  @override
  TaskFilterState build() => const TaskFilterState();

  void setPriority(TaskPriorityFilter priority) {
    state = state.copyWith(priority: priority);
  }

  void setStatus(TaskStatusFilter status) {
    state = state.copyWith(status: status);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearFilters() {
    state = state.copyWith(
      priority: TaskPriorityFilter.all,
      status: TaskStatusFilter.all,
    );
  }

  void clearAll() {
    state = const TaskFilterState();
  }
}

/// Applies priority, status, and title search filters in memory and keeps
/// tasks sorted by `dueDate` ascending.
final filteredTasksProvider = Provider<AsyncValue<List<TaskModel>>>((ref) {
  final tasksAsync = ref.watch(rawTasksProvider);
  final filter = ref.watch(taskFilterProvider);

  return tasksAsync.whenData((tasks) {
    return applyTaskFiltersAndSort(tasks, filter);
  });
});

/// Groups filtered & sorted tasks into "Overdue", "Today", "Tomorrow",
/// "This week", and "Later" sections.
final groupedTasksProvider = Provider<AsyncValue<List<TaskSection>>>((ref) {
  final filteredAsync = ref.watch(filteredTasksProvider);
  return filteredAsync.whenData(groupTasksBySection);
});

/// Pure helper used by [filteredTasksProvider] (also easy to unit test).
List<TaskModel> applyTaskFiltersAndSort(
  List<TaskModel> tasks,
  TaskFilterState filter,
) {
  final query = filter.searchQuery.trim().toLowerCase();

  final filtered = tasks.where((task) {
    final matchesPriority = switch (filter.priority) {
      TaskPriorityFilter.all => true,
      TaskPriorityFilter.low => task.priority == TaskPriority.low,
      TaskPriorityFilter.medium => task.priority == TaskPriority.medium,
      TaskPriorityFilter.high => task.priority == TaskPriority.high,
    };

    final matchesStatus = switch (filter.status) {
      TaskStatusFilter.all => true,
      TaskStatusFilter.completed => task.completed,
      TaskStatusFilter.incomplete => !task.completed,
    };

    final matchesSearch =
        query.isEmpty || task.title.toLowerCase().contains(query);

    return matchesPriority && matchesStatus && matchesSearch;
  }).toList();

  filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return filtered;
}

/// Pure helper that groups tasks into human-friendly date buckets.
List<TaskSection> groupTasksBySection(
  List<TaskModel> tasks, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final tomorrow = today.add(const Duration(days: 1));
  final thisWeekEnd = today.add(const Duration(days: 6));

  final overdue = <TaskModel>[];
  final todayTasks = <TaskModel>[];
  final tomorrowTasks = <TaskModel>[];
  final thisWeekTasks = <TaskModel>[];
  final laterTasks = <TaskModel>[];

  for (final task in tasks) {
    final dueDay = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
    );

    if (dueDay.isBefore(today)) {
      overdue.add(task);
    } else if (dueDay == today) {
      todayTasks.add(task);
    } else if (dueDay == tomorrow) {
      tomorrowTasks.add(task);
    } else if (!dueDay.isAfter(thisWeekEnd)) {
      thisWeekTasks.add(task);
    } else {
      laterTasks.add(task);
    }
  }

  return [
    if (overdue.isNotEmpty) TaskSection(title: 'Overdue', tasks: overdue),
    if (todayTasks.isNotEmpty) TaskSection(title: 'Today', tasks: todayTasks),
    if (tomorrowTasks.isNotEmpty)
      TaskSection(title: 'Tomorrow', tasks: tomorrowTasks),
    if (thisWeekTasks.isNotEmpty)
      TaskSection(title: 'This week', tasks: thisWeekTasks),
    if (laterTasks.isNotEmpty) TaskSection(title: 'Later', tasks: laterTasks),
  ];
}

/// Handles task write operations and tracks loading state.
final taskControllerProvider =
    NotifierProvider<TaskController, bool>(TaskController.new);

class TaskController extends Notifier<bool> {
  @override
  bool build() => false;

  String? get _uid => ref.read(authStateProvider).asData?.value?.uid;

  Future<String?> addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) {
    final uid = _uid;
    if (uid == null) return Future.value('You must be signed in.');
    return _runTaskAction(
      () => ref.read(taskRepositoryProvider).addTask(
            uid: uid,
            title: title,
            description: description,
            dueDate: dueDate,
            priority: priority,
          ),
    );
  }

  Future<String?> updateTask(TaskModel task) {
    final uid = _uid;
    if (uid == null) return Future.value('You must be signed in.');
    return _runTaskAction(
      () => ref.read(taskRepositoryProvider).updateTask(uid: uid, task: task),
    );
  }

  Future<String?> toggleCompleted(TaskModel task) {
    final uid = _uid;
    if (uid == null) return Future.value('You must be signed in.');
    return _runTaskAction(
      () => ref.read(taskRepositoryProvider).toggleCompleted(
            uid: uid,
            taskId: task.id,
            completed: !task.completed,
          ),
    );
  }

  Future<String?> deleteTask(String taskId) {
    final uid = _uid;
    if (uid == null) return Future.value('You must be signed in.');
    return _runTaskAction(
      () => ref.read(taskRepositoryProvider).deleteTask(
            uid: uid,
            taskId: taskId,
          ),
    );
  }

  Future<String?> _runTaskAction(Future<void> Function() action) async {
    state = true;
    try {
      await action();
      return null;
    } on FirebaseException catch (e) {
      return e.message ?? 'Could not save task. Please try again.';
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      state = false;
    }
  }
}
