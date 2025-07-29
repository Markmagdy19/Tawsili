import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants.dart';

class ApiServiceReset {
  // Make _dio static final and initialize it with BaseOptions
  static final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  ApiServiceReset() {
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true, error: true));
    }
  }

  Future<Map<String, dynamic>> resetPassword(String newPassword, String confirmPassword, String phone) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/auth/reset-password',
        data: {
          'new_password': newPassword,
          'confirm_password': confirmPassword,
          'phone': phone,
        },
      );

      debugPrint('API Response: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': response.data['message'] ?? 'Password reset successfully!'};
      } else {
        return {'success': false, 'message': response.data['message'] ?? 'Failed to reset password.'};
      }
    } on DioException catch (e) {
      debugPrint('Dio Error: ${e.response?.data}');
      String errorMessage = 'An error occurred. Please try again.';

      if (e.response != null && e.response!.data != null && e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? e.response!.data['error'] ?? 'Server responded with an error.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'No internet connection. Please check your network.';
      } else if (e.type == DioExceptionType.badResponse) {
        errorMessage = 'Server error: ${e.response?.statusCode}. Please try again later.';
      } else if (e.type == DioExceptionType.sendTimeout || e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Connection timeout. Please try again.';
      }
      return {'success': false, 'message': errorMessage};
    } catch (e) {
      debugPrint('Unexpected Error: $e');
      return {'success': false, 'message': 'An unexpected error occurred.'};
    }
  }
}

final apiServiceProvider = Provider<ApiServiceReset>((ref) {
  return ApiServiceReset();
});

class ResetPasswordState {
  final bool isSubmitting;
  final String? message;
  final bool? isSuccess;

  ResetPasswordState({
    this.isSubmitting = false,
    this.message,
    this.isSuccess,
  });

  ResetPasswordState copyWith({
    bool? isSubmitting,
    String? message,
    bool? isSuccess,
  }) {
    return ResetPasswordState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      message: message,
      isSuccess: isSuccess,
    );
  }
}

class ResetPasswordNotifier extends StateNotifier<ResetPasswordState> {
  final ApiServiceReset _apiService;

  ResetPasswordNotifier(this._apiService) : super(ResetPasswordState());

  void resetMessage() {
    state = state.copyWith(message: null, isSuccess: null);
  }

  Future<void> submitPasswordReset(String newPassword, String confirmPassword, String phone) async {
    state = state.copyWith(isSubmitting: true, message: null, isSuccess: null);

    try {
      final result = await _apiService.resetPassword(newPassword, confirmPassword, phone);

      state = state.copyWith(
        isSubmitting: false,
        isSuccess: result['success'],
        message: result['message'],
      );
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        isSuccess: false,
        message: 'An unexpected error occurred.',
      );
    }
  }
}

final resetPasswordNotifierProvider =
StateNotifierProvider<ResetPasswordNotifier, ResetPasswordState>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return ResetPasswordNotifier(apiService);
});
