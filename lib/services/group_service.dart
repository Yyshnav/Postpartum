import 'package:dio/dio.dart';
import '../models/family_group.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';

class GroupService {
  final Dio _dio = DioClient().dio;

  // Create a new family group
  Future<Map<String, dynamic>> createGroup({
    required String groupName,
    required String motherName,
    required DateTime birthDate,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.createGroup,
        data: {
          'groupName': groupName,
          'motherName': motherName,
          'birthDate': birthDate.toIso8601String(),
        },
      );

      final data = response.data;

      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'group': data['group'] != null
              ? FamilyGroup.fromJson(data['group'])
              : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create group',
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

  // Join a family group using code
  Future<Map<String, dynamic>> joinGroup({
    required String groupCode,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.joinGroup,
        data: {
          'groupCode': groupCode,
        },
      );

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'group': data['group'] != null
              ? FamilyGroup.fromJson(data['group'])
              : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to join group',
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

  // Get user's group
  Future<Map<String, dynamic>> getMyGroup() async {
    try {
      final response = await _dio.get(ApiConfig.myGroup);

      final data = response.data;
      print('🌐 [GroupService] getMyGroup response: $data');

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'group': data['group'] != null
              ? FamilyGroup.fromJson(data['group'])
              : null,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get group',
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

  // Update group details (Admin only)
  Future<Map<String, dynamic>> updateGroup({
    required String groupId,
    String? groupName,
    String? motherName,
    DateTime? birthDate,
    Map<String, dynamic>? emergencyContacts,
  }) async {
    try {
      print('🌐 [GroupService] Updating group $groupId');
      print('🌐 [GroupService] Data: $emergencyContacts');
      final response = await _dio.put(
        '${ApiConfig.groups}/$groupId',
        data: {
          if (groupName != null) 'groupName': groupName,
          if (motherName != null) 'motherName': motherName,
          if (birthDate != null) 'birthDate': birthDate.toIso8601String(),
          if (emergencyContacts != null) 'emergencyContacts': emergencyContacts,
        },
      );

      final data = response.data;
      print('🌐 [GroupService] Response: $data');

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'group': data['group'] != null
              ? FamilyGroup.fromJson(data['group'])
              : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update group',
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
