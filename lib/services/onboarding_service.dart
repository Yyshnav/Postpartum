import 'package:dio/dio.dart';
import '../models/mother_onboarding_data.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';

class OnboardingService {
  final Dio _dio = DioClient().dio;

  Future<Map<String, dynamic>> completeOnboarding(
      MotherOnboardingData data) async {
    try {
      final response = await _dio.put(
        ApiConfig.completeOnboarding,
        data: {
          'deliveryDate': data.deliveryDate?.toIso8601String(),
          'partnerContact': data.partnerContact,
          'doctorContact': data.doctorContact,
          'supportContact': data.supportContact,
          // Other data
          'age': data.age,
          'deliveryType': data.deliveryType,
          'birthComplications': data.birthComplications,
          'babyName': data.babyName,
          'babyGender': data.babyGender,
          'babyWeight': data.babyWeight,
          'healthConditions': data.healthConditions,
          'allergies': data.allergies,
          'medications': data.medications,
          'mentalHealthStatus': data.mentalHealthStatus,
          'topicsOfInterest': data.topicsOfInterest,
          'feedingMethod': data.feedingMethod,
          'babyCareResponsibility': data.babyCareResponsibility,
          // etc...
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return {
          'success': true,
          'message': response.data['message'],
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to update onboarding data',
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
