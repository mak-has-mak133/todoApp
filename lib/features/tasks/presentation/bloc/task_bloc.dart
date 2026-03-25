import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:my_app/features/tasks/domain/usecasses/task_usecases.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task_entity.dart';

part 'task_event_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksStreamUseCase getTasksStreamUseCase;
  final AddTaskUseCase addTaskUseCase;
  final UpdateTaskUseCase updateTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final _uuid = const Uuid();

  TaskBloc({
    required this.getTasksStreamUseCase,
    required this.addTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
  }) : super(TaskInitial()) {
    on<TaskLoadRequested>(_onLoadRequested);
    on<TaskAddRequested>(_onAddRequested);
    on<TaskToggleRequested>(_onToggleRequested);
    on<TaskDeleteRequested>(_onDeleteRequested);
    on<TaskUpdateRequested>(_onUpdateRequested);
  }

  Future<void> _onLoadRequested(
    TaskLoadRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    await emit.forEach<List<TaskEntity>>(
      getTasksStreamUseCase(event.userId),
      onData: (tasks) => TaskLoaded(tasks),
      onError: (error, _) => TaskError(error.toString()),
    );
  }

  Future<void> _onAddRequested(
    TaskAddRequested event,
    Emitter<TaskState> emit,
  ) async {
    final task = TaskEntity(
      id: _uuid.v4(),
      userId: event.userId,
      title: event.title,
      description: event.description,
      isCompleted: false,
      createdAt: DateTime.now(),
      dueDate: event.dueDate,
    );
    final result = await addTaskUseCase(task);
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) => null, // stream will update
    );
  }

  Future<void> _onToggleRequested(
    TaskToggleRequested event,
    Emitter<TaskState> emit,
  ) async {
    final updated = event.task.copyWith(isCompleted: !event.task.isCompleted);
    final result = await updateTaskUseCase(updated);
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) => null,
    );
  }

  Future<void> _onDeleteRequested(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    final result = await deleteTaskUseCase(
      DeleteTaskParams(taskId: event.taskId, userId: event.userId),
    );
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) => null,
    );
  }

  Future<void> _onUpdateRequested(
    TaskUpdateRequested event,
    Emitter<TaskState> emit,
  ) async {
    final result = await updateTaskUseCase(event.task);
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) => null,
    );
  }
}
