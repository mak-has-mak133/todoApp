import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

// Get Tasks
class GetTasksUseCase implements UseCase<List<TaskEntity>, String> {
  final TaskRepository repository;
  GetTasksUseCase(this.repository);

  @override
  Future<Either<Failure, List<TaskEntity>>> call(String userId) {
    return repository.getTasks(userId);
  }
}

// Get Tasks Stream
class GetTasksStreamUseCase {
  final TaskRepository repository;
  GetTasksStreamUseCase(this.repository);

  Stream<List<TaskEntity>> call(String userId) {
    return repository.getTasksStream(userId);
  }
}

// Add Task
class AddTaskUseCase implements UseCase<TaskEntity, TaskEntity> {
  final TaskRepository repository;
  AddTaskUseCase(this.repository);

  @override
  Future<Either<Failure, TaskEntity>> call(TaskEntity task) {
    return repository.addTask(task);
  }
}

// Update Task
class UpdateTaskUseCase implements UseCase<TaskEntity, TaskEntity> {
  final TaskRepository repository;
  UpdateTaskUseCase(this.repository);

  @override
  Future<Either<Failure, TaskEntity>> call(TaskEntity task) {
    return repository.updateTask(task);
  }
}

// Delete Task
class DeleteTaskUseCase implements UseCase<void, DeleteTaskParams> {
  final TaskRepository repository;
  DeleteTaskUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteTaskParams params) {
    return repository.deleteTask(params.taskId, params.userId);
  }
}

class DeleteTaskParams extends Equatable {
  final String taskId;
  final String userId;

  const DeleteTaskParams({required this.taskId, required this.userId});

  @override
  List<Object> get props => [taskId, userId];
}
