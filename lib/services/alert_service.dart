import 'package:dio/dio.dart';
import '../models/alert_model.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';

class AlertService {
  final Dio _dio = DioClient().dio;

  Future<Map<String, dynamic>> getAlerts() async {
    try {
      final response = await _dio.get(ApiConfig.alerts);

      final data = response.data;
      if (response.statusCode == 200 && data['success'] == true) {
        final List list = (data['alerts'] as List?) ?? [];
        final List<Alert> alerts = list.map((e) => Alert.fromJson(e)).toList();
        return {'success': true, 'alerts': alerts};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to get alerts'
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error: ${e.message}'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> createAlert(String type, String message) async {
    try {
      final response = await _dio.post(
        ApiConfig.createAlert,
        data: {
          'type': type,
          'message': message,
        },
      );

      final data = response.data;
      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'alert': data['alert'] != null ? Alert.fromJson(data['alert']) : null
        };
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to create alert'
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error: ${e.message}'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
