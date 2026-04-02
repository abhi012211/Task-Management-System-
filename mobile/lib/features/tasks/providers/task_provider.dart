import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/task.dart';
import '../repository/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TaskRepository(apiClient: apiClient);
});

class TaskState {
  final bool isLoading;
  final List<TaskModel> tasks;
  final String? error;
  final int page;
  final int totalPages;
  final String? status;
  final String? search;

  TaskState({
    this.isLoading = false,
    this.tasks = const [],
    this.error,
    this.page = 1,
    this.totalPages = 1,
    this.status = 'all',
    this.search,
  });

  TaskState copyWith({
    bool? isLoading,
    List<TaskModel>? tasks,
    String? error,
    int? page,
    int? totalPages,
    String? status,
    String? search,
  }) {
    return TaskState(
      isLoading: isLoading ?? this.isLoading,
      tasks: tasks ?? this.tasks,
      error: error ?? this.error,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      status: status ?? this.status,
      search: search ?? this.search,
    );
  }
}

class TaskNotifier extends Notifier<TaskState> {
  @override
  TaskState build() {
    // Initial fetch
    Future.microtask(() => fetchTasks());
    return TaskState();
  }

  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  Future<void> fetchTasks({bool refresh = false}) async {
    if (state.isLoading) return;

    if (refresh) {
      state = state.copyWith(page: 1, tasks: []);
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final paginated = await _repository.getTasks(
        page: state.page,
        status: state.status,
        search: state.search,
      );

      final updatedTasks = refresh ? paginated.tasks : [...state.tasks, ...paginated.tasks];

      state = state.copyWith(
        isLoading: false,
        tasks: updatedTasks,
        totalPages: paginated.totalPages,
        page: state.page + 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _mapError(e));
    }
  }

  void updateFilters({String? status, String? search}) {
    state = state.copyWith(status: status, search: search, page: 1, tasks: []);
    fetchTasks();
  }

  Future<void> createTask(String title, String? description) async {
    try {
      final newTask = await _repository.createTask(title, description);
      state = state.copyWith(tasks: [newTask, ...state.tasks]);
    } catch (e) {
      state = state.copyWith(error: _mapError(e));
    }
  }

  Future<void> updateTask(int id, String title, String? description) async {
    try {
      final updatedTask = await _repository.updateTask(id, title, description);
      state = state.copyWith(
        tasks: state.tasks.map((t) => t.id == id ? updatedTask : t).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: _mapError(e));
    }
  }

  Future<void> toggleTask(int id) async {
    try {
      final updatedTask = await _repository.toggleTask(id);
      state = state.copyWith(
        tasks: state.tasks.map((t) => t.id == id ? updatedTask : t).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: _mapError(e));
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _repository.deleteTask(id);
      state = state.copyWith(
        tasks: state.tasks.where((t) => t.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: _mapError(e));
    }
  }

  String _mapError(dynamic e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Connection failed. Please check if the backend is running.';
      }
      final responseData = e.response?.data;
      if (responseData is Map && responseData['error'] != null) {
        return responseData['error'].toString();
      }
      return e.message ?? 'A network error occurred';
    }
    return e.toString();
  }
}

final taskProvider = NotifierProvider<TaskNotifier, TaskState>(TaskNotifier.new);
