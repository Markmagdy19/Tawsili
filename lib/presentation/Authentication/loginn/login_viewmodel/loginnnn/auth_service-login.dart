// auth_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/constants.dart';

final dioProvider = Provider((ref) => Dio());

class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  Future<void> login(String phoneNumber, String password) async {
    try {
      print('⏳ Attempting login with phone: $phoneNumber');

      final url = '${Constants.baseUrl}/v1/auth/client/login';
      print('🌐 Sending request to: $url');
      print('📦 Request payload: {phone_number: $phoneNumber, password: ******}');

      final response = await _dio.post(
        url,
        data: {
          'phone_number': phoneNumber,
          'password': password,
        },
      );

      print('✅ Response received - Status Code: ${response.statusCode}');
      print('📦 Response data: ${response.data}');

      if (response.statusCode != 200) {
        print('❌ Login failed - Status code: ${response.statusCode}');
        print('🔍 Response data: ${response.data}');
        throw Exception('Login failed with status ${response.statusCode}');
      }

      // Save token if your API returns one
      final token = response.data['token'];
      if (token != null) {
        print('🔑 Token received: ${token.substring(0, 10)}...');
        // Save to shared preferences or secure storage
      } else {
        print('⚠️ No token received in response');
      }

      print('🎉 Login successful!');

    } on DioException catch (e) {
      print('❌ DioException occurred:');
      print('🔧 Error type: ${e.type}');
      print('📡 Response status: ${e.response?.statusCode}');
      print('📝 Response data: ${e.response?.data}');
      print('📌 Error message: ${e.message}');

      final errorMessage = e.response?.data['message'] ?? 'Login failed';
      print('🚨 Throwing error: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('An unexpected error occurred');
    }
  }
}

final authServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return AuthService(dio);
});