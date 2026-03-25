part of 'task_bloc.dart';

// Events
abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

class TaskLoadRequested extends TaskEvent {
  final String userId;
  const TaskLoadRequested(this.userId);
  @override
  List<Object> get props => [userId];
}

class TaskAddRequested extends TaskEvent {
  final String userId;
  final String title;
  final String? description;
  final DateTime? dueDate;

  const TaskAddRequested({
    required this.userId,
    required this.title,
    this.description,
    this.dueDate,
  });
  @override
  List<Object?> get props => [userId, title, description, dueDate];
}

class TaskToggleRequested extends TaskEvent {
  final TaskEntity task;
  const TaskToggleRequested(this.task);
  @override
  List<Object> get props => [task];
}

class TaskDeleteRequested extends TaskEvent {
  final String taskId;
  final String userId;
  const TaskDeleteRequested({required this.taskId, required this.userId});
  @override
  List<Object> get props => [taskId, userId];
}

class TaskUpdateRequested extends TaskEvent {
  final TaskEntity task;
  const TaskUpdateRequested(this.task);
  @override
  List<Object> get props => [task];
}

// States
abstract class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  const TaskLoaded(this.tasks);
  @override
  List<Object> get props => [tasks];

  List<TaskEntity> get pending => tasks.where((t) => !t.isCompleted).toList();
  List<TaskEntity> get completed => tasks.where((t) => t.isCompleted).toList();
}

class TaskError extends TaskState {
  final String message;
  const TaskError(this.message);
  @override
  List<Object> get props => [message];
}
