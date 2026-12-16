import 'package:material_ui/material_ui.dart';

import '../../../../core/constants.dart';
import '../../domain/task_model.dart';

/// Displays a colored priority badge (Low / Medium / High).
class PriorityPill extends StatelessWidget {
  const PriorityPill({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (priority) {
      TaskPriority.low => (
          AppConstants.lowPriorityBg,
          AppConstants.lowPriorityText,
        ),
      TaskPriority.medium => (
          AppConstants.mediumPriorityBg,
          AppConstants.mediumPriorityText,
        ),
      TaskPriority.high => (
          AppConstants.highPriorityBg,
          AppConstants.highPriorityText,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
