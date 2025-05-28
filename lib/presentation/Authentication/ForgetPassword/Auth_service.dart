import 'package:dio/dio.dart';

import '../../../app/constants.dart';

class AuthServiceForget {
  final Dio _dio;

  AuthServiceForget({Dio? dio}) : _dio = dio ?? Dio();


  Future<Map<String, dynamic>> sendOtpAndCheckNumber(String phoneNumber, String apiUrl) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl}/v1/auth/client/forget_password',
        data: {'phoneNumber': phoneNumber}, // Send phone number in the request body
      );

      // Check if the response data is a Map
      if (response.data is Map<String, dynamic>) {
        print('API Response Status Code: ${response.statusCode}');
        print('API Response Data: ${response.data}'); // Print raw response data
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Unexpected API response format: Expected a Map but got ${response.data.runtimeType}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('Dio Error - Status Code: ${e.response?.statusCode}');
        print('Dio Error - Message: ${e.message}');
        // You can re-throw a more specific exception or just the original DioException
        throw DioException(
          requestOptions: e.requestOptions,
          response: e.response,
          type: e.type,
          error: e.error,
          message: e.message,
        );
      } else {
        // Network error (no response from server)
        print('Dio Network Error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      // General unexpected error
      print('An unexpected error occurred: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }
}