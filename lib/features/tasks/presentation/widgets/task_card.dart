import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/task_entity.dart';
import '../bloc/task_bloc.dart';

class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final String userId;

  const TaskCard({
    super.key,
    required this.task,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: _buildDismissBackground(),
      onDismissed: (_) {
        context.read<TaskBloc>().add(
              TaskDeleteRequested(taskId: task.id, userId: userId),
            );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: task.isCompleted ? AppTheme.bgLight : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isCompleted ? AppTheme.divider : AppTheme.divider,
            width: 1,
          ),
          boxShadow: task.isCompleted
              ? []
              : [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.read<TaskBloc>().add(TaskToggleRequested(task)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCheckbox(context),
                const SizedBox(width: 14),
                Expanded(child: _buildContent()),
                _buildDeleteButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<TaskBloc>().add(TaskToggleRequested(task)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 26,
        height: 26,
        margin: const EdgeInsets.only(top: 2),
        decoration: BoxDecoration(
          color: task.isCompleted ? AppTheme.success : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: task.isCompleted ? AppTheme.success : AppTheme.textLight,
            width: 1.8,
          ),
        ),
        child: task.isCompleted
            ? const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 16,
              )
            : null,
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: task.isCompleted ? AppTheme.textLight : AppTheme.textDark,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            decorationColor: AppTheme.textLight,
          ),
        ),
        if (task.description != null && task.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            task.description!,
            style: TextStyle(
              fontSize: 13,
              color: task.isCompleted ? AppTheme.textLight : AppTheme.textMid,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              decorationColor: AppTheme.textLight,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (task.dueDate != null) ...[
          const SizedBox(height: 8),
          _buildDueDate(),
        ],
      ],
    );
  }

  Widget _buildDueDate() {
    final now = DateTime.now();
    final isOverdue = task.dueDate!.isBefore(now) && !task.isCompleted;
    final color = isOverdue ? AppTheme.accent : AppTheme.textMid;

    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: 12,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (isOverdue) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Overdue',
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDeleteButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<TaskBloc>().add(
              TaskDeleteRequested(taskId: task.id, userId: userId),
            );
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.delete_outline_rounded,
          size: 18,
          color: AppTheme.textLight,
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.delete_rounded,
        color: AppTheme.accent,
        size: 24,
      ),
    );
  }
}
