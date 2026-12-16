import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants.dart';
import '../../domain/task_model.dart';
import 'priority_pill.dart';

/// Rounded white card representing a single task in the list.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleCompleted,
    required this.onTap,
    required this.onDelete,
  });

  final TaskModel task;
  final VoidCallback onToggleCompleted;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedDate = task.dueDate.year == now.year
        ? DateFormat('d MMM').format(task.dueDate)
        : DateFormat('d MMM yyyy').format(task.dueDate);

    return Container(
      decoration: BoxDecoration(
        color: AppConstants.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                InkWell(
                  onTap: onToggleCompleted,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: task.completed
                            ? AppConstants.primaryPurple
                            : Colors.transparent,
                        border: Border.all(
                          color: task.completed
                              ? AppConstants.primaryPurple
                              : AppConstants.textSecondary.withValues(
                                  alpha: 0.5,
                                ),
                          width: 2,
                        ),
                      ),
                      child: task.completed
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: task.completed
                              ? AppConstants.textSecondary
                              : AppConstants.textPrimary,
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: AppConstants.textSecondary.withValues(
                              alpha: 0.85,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PriorityPill(priority: task.priority),
                const SizedBox(width: 2),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete task',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppConstants.textSecondary.withValues(alpha: 0.8),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
