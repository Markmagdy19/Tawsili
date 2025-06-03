import 'package:dio/dio.dart';

import '../../../app/constants.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  Future<Response> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? address, // Make address nullable as it's optional
    int? defaultPaymentMethod, // Make payment method nullable
  }) async {
    try {

    final response = await _dio.post(
      '${Constants.baseUrl}/v1/auth/client/register',
        data: {
          'fullName': fullName,
          'email': email,
          'phone': phone,
          if (address != null && address.isNotEmpty) 'address': address,
          if (defaultPaymentMethod != null) 'defaultPaymentMethod': defaultPaymentMethod,
        },
      );
      return response;
    } on DioException catch (e) {
      // Handle Dio errors (e.g., network issues, server errors)
      print('Dio error: $e');
      print('Response data: ${e.response?.data}');
      throw Exception('Failed to update profile: ${e.message}');
    } catch (e) {
      // Handle other potential errors
      print('General error: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }
}