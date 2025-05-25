import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants.dart';

final dioProvider = Provider((ref) => Dio());

class AuthApiService {
  final Dio _dio;

  AuthApiService(this._dio);

  Future<void> requestPasswordResetOtp(String phoneNumber) async {
    try {
      final response = await _dio.post(
          '${Constants.baseUrl}/v1/auth/client/forget_password',
        data: {'phone_number': phoneNumber},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to send OTP');
      }
    } on DioException catch (e) {
      throw Exception('Error: ${e.response?.data['message'] ?? e.message}');
    }
  }

  Future<void> verifyOtpAndResetPassword({
    required String phoneNumber,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
          '${Constants.baseUrl}/v1/auth/client/forget_password_otp',
          data: {
            'phone_number': phoneNumber,
            'otp': otp,
            'new_password': newPassword,
          });

      if (response.statusCode != 200) {
        throw Exception('Failed to reset password');
      }
    } on DioException catch (e) {
      throw Exception('Error: ${e.response?.data['message'] ?? e.message}');
    }
  }
}

final authApiServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return AuthApiService(dio);
});