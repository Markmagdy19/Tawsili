import 'package:dio/dio.dart';

import '../../../app/constants.dart';

class AuthServiceForget {
  final Dio _dio;

  AuthServiceForget({Dio? dio}) : _dio = dio ?? Dio(
    BaseOptions(
      followRedirects: true, // Enable following redirects
      maxRedirects: 5,       // Set a maximum number of redirects to follow (e.g., 5)
    ),
  );


  Future<Map<String, dynamic>> sendOtpAndCheckNumber(String phoneNumber, Map<String, dynamic> headers) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/auth/forgot-password',
        data: {'phone': phoneNumber}, // <--- CORRECTED: Changed from 'phoneNumber' to 'phone'
        options: Options(headers: headers), // Add headers to the request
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

        // Re-throw DioException to be caught by the calling widget for specific error handling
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