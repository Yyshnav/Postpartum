import 'package:dio/dio.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';
import '../models/medication.dart';

class MedicationService {
  final Dio _dio = DioClient().dio;

  /// Get all medications for the current user
  Future<Map<String, dynamic>> getMedications() async {
    try {
      print('💊 [MedicationService] Fetching medications...');
      final response = await _dio.get(ApiConfig.medications);
      print('💊 [MedicationService] Response: ${response.data}');

      if (response.data['success'] == true) {
        final List<dynamic> medicationsJson =
            response.data['medications'] ?? [];
        final medications =
            medicationsJson.map((json) => Medication.fromJson(json)).toList();

        return {
          'success': true,
          'medications': medications,
        };
      }

      return response.data;
    } on DioException catch (e) {
      print('💊 [MedicationService] DioException: ${e.message}');
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to fetch medications'
      };
    } catch (e) {
      print('💊 [MedicationService] Error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Create a new medication
  Future<Map<String, dynamic>> createMedication({
    required String name,
    required String dosage,
    required String schedule,
    required DateTime nextDose,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.createMedication,
        data: {
          'name': name,
          'dosage': dosage,
          'schedule': schedule,
          'nextDose': nextDose.toIso8601String(),
          if (notes != null) 'notes': notes,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to create medication'
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Mark medication as taken
  Future<Map<String, dynamic>> markAsTaken({
    required String medicationId,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiConfig.medications}/$medicationId/taken',
      );
      return response.data;
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to update medication'
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Delete a medication
  Future<Map<String, dynamic>> deleteMedication({
    required String medicationId,
  }) async {
    try {
      final response = await _dio.delete(
        '${ApiConfig.medications}/$medicationId',
      );
      return response.data;
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to delete medication'
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
