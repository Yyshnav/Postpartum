import 'package:dio/dio.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';

class HealthService {
  final Dio _dio = DioClient().dio;

  /// Log comprehensive health data including physical and mental metrics
  Future<Map<String, dynamic>> logHealthData({
    required String date,
    // Physical metrics
    String? bodyComfort,
    String? pain,
    String? waterIntake,
    String? sleepDuration,
    List<String>? symptoms,
    String? bleedingStatus,
    String? incisionStatus,
    String? medicationStatus,
    String? restStatus,
    String? physicalNotes,
    // Mental metrics
    String? emotionalState,
    String? emotionalEnergy,
    String? motivation,
    String? negativeThoughts,
    String? anxietyLevel,
    String? supportPerception,
    String? mentalNotes,
    // Legacy fields for backward compatibility
    String? mood,
    String? energy,
    String? sleep,
    String? notes,
  }) async {
    try {
      print('🏥 [HealthService] Logging health data for $date...');

      // Map pain string to number if needed
      dynamic painValue = pain;
      if (pain != null) {
        const painMap = {
          "No": 0,
          "Mild": 3,
          "Moderate": 6,
          "Severe": 10,
        };
        painValue = painMap[pain] ?? 0;
      }

      final response = await _dio.post(
        ApiConfig.logHealth,
        data: {
          'logDate': date, // Use logDate to match backend schema
          // Physical health data
          if (bodyComfort != null) 'bodyComfort': bodyComfort,
          if (pain != null) 'pain': painValue,
          if (waterIntake != null) 'waterIntake': waterIntake,
          if (sleepDuration != null) 'sleepDuration': sleepDuration,
          if (symptoms != null && symptoms.isNotEmpty) 'symptoms': symptoms,
          if (bleedingStatus != null) 'bleedingStatus': bleedingStatus,
          if (incisionStatus != null) 'incisionStatus': incisionStatus,
          if (medicationStatus != null) 'medicationStatus': medicationStatus,
          if (restStatus != null) 'restStatus': restStatus,
          if (physicalNotes != null) 'physicalNotes': physicalNotes,
          // Mental health data
          if (emotionalState != null) 'emotionalState': emotionalState,
          if (emotionalEnergy != null) 'emotionalEnergy': emotionalEnergy,
          if (motivation != null) 'motivation': motivation,
          if (negativeThoughts != null) 'negativeThoughts': negativeThoughts,
          if (anxietyLevel != null) 'anxietyLevel': anxietyLevel,
          if (supportPerception != null) 'supportPerception': supportPerception,
          if (mentalNotes != null) 'mentalNotes': mentalNotes,
          // Legacy fields
          if (mood != null) 'mood': mood,
          if (energy != null) 'energy': energy,
          if (sleep != null) 'sleep': sleep,
          if (notes != null) 'notes': notes,
        },
      );

      print('🏥 [HealthService] Health data logged successfully');
      return response.data;
    } on DioException catch (e) {
      print('🏥 [HealthService] DioException: ${e.message}');
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to log health data'
      };
    } catch (e) {
      print('🏥 [HealthService] Error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Log physical health check specifically
  Future<Map<String, dynamic>> logPhysicalCheck({
    required String date,
    required String bodyComfort,
    required String pain,
    required String waterIntake,
    required String sleepDuration,
    required List<String> symptoms,
    required String bleedingStatus,
    String? incisionStatus,
    required String medicationStatus,
    required String restStatus,
    String? notes,
  }) async {
    return logHealthData(
      date: date,
      bodyComfort: bodyComfort,
      pain: pain,
      waterIntake: waterIntake,
      sleepDuration: sleepDuration,
      symptoms: symptoms,
      bleedingStatus: bleedingStatus,
      incisionStatus: incisionStatus,
      medicationStatus: medicationStatus,
      restStatus: restStatus,
      physicalNotes: notes,
    );
  }

  /// Log mental health check specifically
  Future<Map<String, dynamic>> logMentalCheck({
    required String date,
    required String emotionalState,
    required String emotionalEnergy,
    required String motivation,
    required String negativeThoughts,
    required String anxietyLevel,
    required String supportPerception,
    String? notes,
  }) async {
    return logHealthData(
      date: date,
      emotionalState: emotionalState,
      emotionalEnergy: emotionalEnergy,
      motivation: motivation,
      negativeThoughts: negativeThoughts,
      anxietyLevel: anxietyLevel,
      supportPerception: supportPerception,
      mentalNotes: notes,
    );
  }

  /// Get health logs (last 7 days by default)
  Future<Map<String, dynamic>> getHealthLogs() async {
    try {
      print('🏥 [HealthService] Fetching health logs...');
      final response = await _dio.get(ApiConfig.health);
      print('🏥 [HealthService] Health logs fetched successfully');
      return response.data;
    } on DioException catch (e) {
      print('🏥 [HealthService] DioException: ${e.message}');
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to fetch health logs'
      };
    } catch (e) {
      print('🏥 [HealthService] Error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Get health log for a specific date
  Future<Map<String, dynamic>> getHealthLogByDate(String date) async {
    try {
      print('🏥 [HealthService] Fetching health log for $date...');
      final response = await _dio.get('${ApiConfig.health}/$date');
      return response.data;
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ??
            e.message ??
            'Failed to fetch health log'
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
