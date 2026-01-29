import 'package:dio/dio.dart';
import '../../models/task.dart';
import '../../utils/api_config.dart';
import '../../services/dio_client.dart';

class AdminService {
  final Dio _dio = DioClient().dio;

  // Create a new task (Admin)
  Future<Map<String, dynamic>> createTask({
    required String title,
    String? description,
    String? assignedTo,
    String? priority,
    DateTime? dueDate,
    String? category,
    String? type,
    int? frequency,
    List<String>? times,
    int? durationDays,
    String? startDate,
    List<int>? daysOfWeek,
  }) async {
    try {
      final body = {
        'title': title,
        'assignedTo': assignedTo, // Always include the key
        if (description != null) 'description': description,
        if (priority != null) 'priority': priority,
        if (dueDate != null) 'dueDate': dueDate.toIso8601String(),
        if (category != null) 'category': category,
        if (type != null) 'type': type,
        if (frequency != null) 'frequency': frequency,
        if (times != null) 'times': times,
        if (durationDays != null) 'durationDays': durationDays,
        if (startDate != null) 'startDate': startDate,
        if (daysOfWeek != null) 'daysOfWeek': daysOfWeek,
      };

      final response = await _dio.post(
        ApiConfig.createTask,
        data: body,
      );

      final data = response.data;

      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'task': data['task'] != null ? Task.fromJson(data['task']) : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create task',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Get all tasks (Admin view)
  Future<Map<String, dynamic>> getAllTasks() async {
    try {
      final response = await _dio.get(ApiConfig.tasks);

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        final List list = (data['tasks'] as List?) ?? [];
        final tasks = list.map((taskJson) => Task.fromJson(taskJson)).toList();
        return {
          'success': true,
          'tasks': tasks,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get tasks',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Update task (Admin)
  Future<Map<String, dynamic>> updateTask(
      String taskId, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.put(
        '/tasks/$taskId',
        data: updates,
      );

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'task': data['task'] != null ? Task.fromJson(data['task']) : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update task',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Delete task (Admin)
  Future<Map<String, dynamic>> deleteTask(String taskId) async {
    try {
      final response = await _dio.delete('/tasks/$taskId');

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to delete task',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }
}
