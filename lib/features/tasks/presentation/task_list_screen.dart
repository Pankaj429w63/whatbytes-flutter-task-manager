import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants.dart';
import '../../../core/snackbar_helper.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/task_model.dart';
import 'add_edit_task_screen.dart';
import 'task_providers.dart';
import 'widgets/task_card.dart';
import 'widgets/task_filter_sheet.dart';

/// Main dashboard showing the purple header, search bar, grouped task list,
/// overview tab, and floating "+" button to add tasks.
class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  final _searchController = TextEditingController();
  int _selectedTab = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddEditTask([TaskModel? task]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditTaskScreen(task: task),
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const TaskFilterSheet(),
    );
  }

  Future<void> _confirmDelete(TaskModel task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;

    final error =
        await ref.read(taskControllerProvider.notifier).deleteTask(task.id);
    if (!mounted) return;
    if (error != null) {
      showAppSnackBar(context, error, isError: true);
    } else {
      showAppSnackBar(context, 'Task deleted.');
    }
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text('You can log back in anytime with your email.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(taskFilterProvider);
    final hasFilterSelections = filter.priority != TaskPriorityFilter.all ||
        filter.status != TaskStatusFilter.all;

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: Column(
        children: [
          _PurpleHeader(
            searchController: _searchController,
            hasFilterSelections: hasFilterSelections,
            onSearchChanged: (value) {
              ref.read(taskFilterProvider.notifier).setSearchQuery(value);
            },
            onClearSearch: () {
              _searchController.clear();
              ref.read(taskFilterProvider.notifier).setSearchQuery('');
            },
            onOpenFilter: _openFilterSheet,
            onLogout: _confirmLogout,
            showSearchBar: _selectedTab == 0,
            subtitle: _selectedTab == 0 ? 'My tasks' : 'Task overview',
          ),
          Expanded(
            child: _selectedTab == 0
                ? _TasksBody(
                    hasFilterSelections: hasFilterSelections,
                    onResetFilters: () {
                      _searchController.clear();
                      ref.read(taskFilterProvider.notifier).clearAll();
                    },
                    onToggleTask: (task) async {
                      final error = await ref
                          .read(taskControllerProvider.notifier)
                          .toggleCompleted(task);
                      if (error != null && context.mounted) {
                        showAppSnackBar(context, error, isError: true);
                      }
                    },
                    onEditTask: _openAddEditTask,
                    onDeleteTask: _confirmDelete,
                  )
                : _OverviewBody(onLogout: _confirmLogout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddEditTask(),
        tooltip: 'Add task',
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 8,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavBarItem(
              icon: Icons.checklist_rounded,
              label: 'Tasks',
              selected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
            const SizedBox(width: 48),
            _NavBarItem(
              icon: Icons.pie_chart_outline_rounded,
              label: 'Overview',
              selected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _PurpleHeader extends StatelessWidget {
  const _PurpleHeader({
    required this.searchController,
    required this.hasFilterSelections,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onOpenFilter,
    required this.onLogout,
    required this.showSearchBar,
    required this.subtitle,
  });

  final TextEditingController searchController;
  final bool hasFilterSelections;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenFilter;
  final VoidCallback onLogout;
  final bool showSearchBar;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final todayLabel = DateFormat('d MMM').format(DateTime.now());

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppConstants.primaryPurple,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (showSearchBar)
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          controller: searchController,
                          onChanged: onSearchChanged,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search tasks...',
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppConstants.textSecondary,
                              size: 20,
                            ),
                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    onPressed: onClearSearch,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppConstants.textSecondary,
                                    ),
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    const Expanded(
                      child: Text(
                        'TaskFlow',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (showSearchBar) ...[
                    const SizedBox(width: 8),
                    Stack(
                      children: [
                        IconButton(
                          onPressed: onOpenFilter,
                          tooltip: 'Filter tasks',
                          style: IconButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.18),
                          ),
                          icon: const Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                          ),
                        ),
                        if (hasFilterSelections)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Colors.amberAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onLogout,
                    tooltip: 'Log out',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Today, $todayLabel',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TasksBody extends ConsumerWidget {
  const _TasksBody({
    required this.hasFilterSelections,
    required this.onResetFilters,
    required this.onToggleTask,
    required this.onEditTask,
    required this.onDeleteTask,
  });

  final bool hasFilterSelections;
  final VoidCallback onResetFilters;
  final ValueChanged<TaskModel> onToggleTask;
  final ValueChanged<TaskModel> onEditTask;
  final ValueChanged<TaskModel> onDeleteTask;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedAsync = ref.watch(groupedTasksProvider);
    final filter = ref.watch(taskFilterProvider);

    return Column(
      children: [
        if (hasFilterSelections)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (filter.priority != TaskPriorityFilter.all)
                        _ActiveFilterTag(
                          label: 'Priority: ${filter.priority.label}',
                        ),
                      if (filter.status != TaskStatusFilter.all)
                        _ActiveFilterTag(
                          label: 'Status: ${filter.status.label}',
                        ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onResetFilters,
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
        Expanded(
          child: groupedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 48,
                      color: AppConstants.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load tasks right now.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            data: (sections) {
              if (sections.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            color: AppConstants.primaryPurpleLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.task_alt_rounded,
                            size: 36,
                            color: AppConstants.primaryPurple,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          filter.hasActiveFilters
                              ? 'No matching tasks'
                              : 'No tasks yet',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppConstants.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          filter.hasActiveFilters
                              ? 'Try clearing your search or changing filters.'
                              : 'Tap the + button below to add your first task.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                        if (filter.hasActiveFilters) ...[
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: onResetFilters,
                            child: const Text('Reset filters'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                itemCount: sections.length,
                itemBuilder: (context, sectionIndex) {
                  final section = sections[sectionIndex];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 10),
                          child: Text(
                            section.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppConstants.textPrimary,
                            ),
                          ),
                        ),
                        ...section.tasks.map(
                          (task) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TaskCard(
                              task: task,
                              onToggleCompleted: () => onToggleTask(task),
                              onTap: () => onEditTask(task),
                              onDelete: () => onDeleteTask(task),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OverviewBody extends ConsumerWidget {
  const _OverviewBody({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).asData?.value;
    final tasks = ref.watch(rawTasksProvider).asData?.value ?? const [];

    final totalCount = tasks.length;
    final completedCount = tasks.where((t) => t.completed).length;
    final pendingCount = totalCount - completedCount;
    final highPriorityCount =
        tasks.where((t) => !t.completed && t.priority == TaskPriority.high).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppConstants.primaryPurpleLight,
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: AppConstants.primaryPurple,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Signed in as',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? 'Unknown user',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _StatCard(
                label: 'Total Tasks',
                value: '$totalCount',
                color: AppConstants.primaryPurple,
              ),
              _StatCard(
                label: 'Pending',
                value: '$pendingCount',
                color: AppConstants.mediumPriorityText,
              ),
              _StatCard(
                label: 'Completed',
                value: '$completedCount',
                color: AppConstants.lowPriorityText,
              ),
              _StatCard(
                label: 'High Priority',
                value: '$highPriorityCount',
                color: AppConstants.highPriorityText,
              ),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppConstants.primaryPurple),
              foregroundColor: AppConstants.primaryPurple,
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'Log out',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppConstants.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFilterTag extends StatelessWidget {
  const _ActiveFilterTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppConstants.primaryPurpleLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppConstants.primaryPurple,
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? AppConstants.primaryPurple : AppConstants.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
