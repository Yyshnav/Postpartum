import 'package:dio/dio.dart';
import '../utils/api_config.dart';
import '../models/appointment.dart';
import 'dio_client.dart';

class AppointmentService {
  final Dio _dio = DioClient().dio;

  // Create a new appointment
  Future<Map<String, dynamic>> createAppointment({
    required String title,
    required String doctor,
    required String date,
    required String time,
    String? location,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.createAppointment,
        data: {
          'title': title,
          'doctor': doctor,
          'date': date,
          'time': time,
          'location': location ?? '',
          'notes': notes ?? '',
        },
      );

      final data = response.data;
      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'appointment': data['appointment'] != null
              ? Appointment.fromJson(data['appointment'])
              : null,
          'message': data['message']
        };
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to create appointment'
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

  // Get all appointments
  Future<Map<String, dynamic>> getAppointments() async {
    try {
      final response = await _dio.get(ApiConfig.appointments);
      final data = response.data;
      if (response.statusCode == 200 && data['success'] == true) {
        final dynamic rawList = data['appointments'];
        print("Raw Appointments Data: $rawList");

        final List<Appointment> appointments = [];
        if (rawList is List) {
          for (var item in rawList) {
            if (item is Map<String, dynamic>) {
              appointments.add(Appointment.fromJson(item));
            } else {
              print("Warning: Item is not a Map: $item");
            }
          }
        }
        return {'success': true, 'appointments': appointments};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to get appointments'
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

  // Toggle appointment completion
  Future<Map<String, dynamic>> toggleAppointment(String id) async {
    try {
      final response = await _dio.put('/appointments/$id/toggle');
      final data = response.data;
      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'appointment': data['appointment'] != null
              ? Appointment.fromJson(data['appointment'])
              : null,
          'message': data['message']
        };
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to toggle appointment'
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
