import 'package:dio/dio.dart';
import '../models/task.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';

class TaskService {
  final Dio _dio = DioClient().dio;

  // Create a new task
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
        'category': category ?? 'General',
        'type': type ?? 'one-time',
        'assignedTo': assignedTo, // Always include the key
        if (description != null && description.isNotEmpty)
          'description': description,
        if (priority != null) 'priority': priority,
        if (dueDate != null) 'dueDate': dueDate.toIso8601String(),
        if (frequency != null) 'frequency': frequency,
        if (times != null) 'times': times,
        if (durationDays != null) 'durationDays': durationDays,
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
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
      if (e.response != null && e.response!.data != null) {
        return {
          'success': false,
          'message': e.response!.data['message'] ?? 'Failed to create task',
        };
      }
      return {
        'success': false,
        'message': 'Network error: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Get all tasks for user's group
  Future<Map<String, dynamic>> getTasks() async {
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

  // Update task
  Future<Map<String, dynamic>> updateTask({
    required String taskId,
    String? title,
    String? description,
    String? assignedTo,
    String? status,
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
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      body['assignedTo'] =
          assignedTo; // Always include the key if passed to update
      if (status != null) body['status'] = status;
      if (priority != null) body['priority'] = priority;
      if (dueDate != null) body['dueDate'] = dueDate.toIso8601String();
      if (category != null) body['category'] = category;
      if (type != null) body['type'] = type;
      if (frequency != null) body['frequency'] = frequency;
      if (times != null) body['times'] = times;
      if (durationDays != null) body['durationDays'] = durationDays;
      if (startDate != null) body['startDate'] = startDate;
      if (daysOfWeek != null) body['daysOfWeek'] = daysOfWeek;

      final response = await _dio.put(
        '/tasks/$taskId',
        data: body,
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

  // Delete task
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
