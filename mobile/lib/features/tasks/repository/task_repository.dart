import '../../../core/api/api_client.dart';
import '../models/task.dart';

class TaskRepository {
  final ApiClient apiClient;

  TaskRepository({required this.apiClient});

  Future<PaginatedTasks> getTasks({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
  }) async {
    final Map<String, dynamic> queryParameters = {
      'page': page,
      'limit': limit,
    };

    if (status != null && status != 'all') {
      queryParameters['status'] = status;
    }

    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    final response = await apiClient.dio.get(
      '/tasks',
      queryParameters: queryParameters,
    );

    final List<dynamic> taskList = response.data['tasks'];
    final tasks = taskList.map((e) => TaskModel.fromJson(e)).toList();

    return PaginatedTasks(
      tasks: tasks,
      total: response.data['pagination']['total'],
      page: response.data['pagination']['page'],
      totalPages: response.data['pagination']['totalPages'],
    );
  }

  Future<TaskModel> createTask(String title, String? description) async {
    final response = await apiClient.dio.post(
      '/tasks',
      data: {
        'title': title,
        'description': description,
      },
    );
    return TaskModel.fromJson(response.data);
  }

  Future<TaskModel> updateTask(int id, String title, String? description) async {
    final response = await apiClient.dio.patch(
      '/tasks/$id',
      data: {
        'title': title,
        'description': description,
      },
    );
    return TaskModel.fromJson(response.data);
  }

  Future<TaskModel> toggleTask(int id) async {
    final response = await apiClient.dio.patch('/tasks/$id/toggle');
    return TaskModel.fromJson(response.data);
  }

  Future<void> deleteTask(int id) async {
    await apiClient.dio.delete('/tasks/$id');
  }
}

class PaginatedTasks {
  final List<TaskModel> tasks;
  final int total;
  final int page;
  final int totalPages;

  PaginatedTasks({
    required this.tasks,
    required this.total,
    required this.page,
    required this.totalPages,
  });
}
