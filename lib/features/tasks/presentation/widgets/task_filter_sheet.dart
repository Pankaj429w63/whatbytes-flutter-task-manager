import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants.dart';
import '../../domain/task_model.dart';
import '../task_providers.dart';

/// Bottom sheet allowing the user to filter tasks by priority and status.
class TaskFilterSheet extends ConsumerWidget {
  const TaskFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    notifier.clearFilters();
                  },
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      color: AppConstants.primaryPurple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Priority',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppConstants.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskPriorityFilter.values.map((option) {
                final selected = filter.priority == option;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: selected,
                  selectedColor: AppConstants.primaryPurpleLight,
                  labelStyle: TextStyle(
                    color: selected
                        ? AppConstants.primaryPurple
                        : AppConstants.textPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  onSelected: (_) => notifier.setPriority(option),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Status',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppConstants.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskStatusFilter.values.map((option) {
                final selected = filter.status == option;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: selected,
                  selectedColor: AppConstants.primaryPurpleLight,
                  labelStyle: TextStyle(
                    color: selected
                        ? AppConstants.primaryPurple
                        : AppConstants.textPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  onSelected: (_) => notifier.setStatus(option),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Apply Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
