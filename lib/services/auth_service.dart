import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_config.dart';
import '../models/user.dart';
import 'dio_client.dart';

class AuthService {
  final Dio _dio = DioClient().dio;

  // Store token and userId locally
  Future<void> _saveAuthData(String token, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_id', userId);
  }

  // Get stored token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Remove auth data (logout)
  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
  }

  // Signup
  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
    required String role,
    String? groupCode,
  }) async {
    try {
      final body = {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      };

      // Add groupCode if provided
      if (groupCode != null && groupCode.isNotEmpty) {
        body['groupCode'] = groupCode;
      }

      final Response response = await _dio.post(
        ApiConfig.signup,
        data: body,
      );

      final data = response.data;

      if (response.statusCode == 201 && data['success'] == true) {
        // Save token
        if (data['token'] != null && data['user'] != null) {
          final user = User.fromJson(data['user']);
          await _saveAuthData(data['token'], user.id);
          return {
            'success': true,
            'user': user,
            'message': data['message'],
          };
        }
        return {
          'success': true,
          'user': data['user'] != null ? User.fromJson(data['user']) : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Signup failed',
        };
      }
    } on DioException catch (e) {
      String message = 'Network error: ${e.message}';
      if (e.response?.data != null && e.response!.data is Map) {
        message = e.response!.data['message'] ?? 'Signup failed';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        // Save token
        if (data['token'] != null && data['user'] != null) {
          final user = User.fromJson(data['user']);
          await _saveAuthData(data['token'], user.id);
          return {
            'success': true,
            'user': user,
            'message': data['message'],
          };
        }
        return {
          'success': true,
          'user': data['user'] != null ? User.fromJson(data['user']) : null,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed',
        };
      }
    } on DioException catch (e) {
      String message = 'Network error: ${e.message}';
      if (e.response?.data != null && e.response!.data is Map) {
        message = e.response!.data['message'] ?? 'Login failed';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Get user profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get(ApiConfig.profile);

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'user': data['user'] != null ? User.fromJson(data['user']) : null,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get profile',
        };
      }
    } on DioException catch (e) {
      String message = 'Network error: ${e.message}';
      if (e.response?.data != null && e.response!.data is Map) {
        message = e.response!.data['message'] ?? message;
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Update user profile
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? email,
  }) async {
    try {
      final response = await _dio.put(
        ApiConfig.profile,
        data: {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
        },
      );

      final data = response.data;

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'user': data['user'] != null ? User.fromJson(data['user']) : null,
          'message': data['message'] ?? 'Profile updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update profile',
        };
      }
    } on DioException catch (e) {
      String message = 'Network error: ${e.message}';
      if (e.response?.data != null && e.response!.data is Map) {
        message = e.response!.data['message'] ?? message;
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    await removeToken();
  }
}
