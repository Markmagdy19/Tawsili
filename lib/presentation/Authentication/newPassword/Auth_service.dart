// lib/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // For debugPrint

class ApiServiceReset {
  final Dio _dio;

  // IMPORTANT: Replace with your actual API base URL
  static const String _baseUrl = 'https://your-api-domain.com/api'; // <--- REPLACE THIS
  static const String _resetPasswordEndpoint = '/reset-password'; // <--- VERIFY THIS ENDPOINT

  ApiServiceReset() : _dio = Dio() {
    _dio.options.baseUrl = _baseUrl;
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true, error: true));
    }
  }

  Future<Map<String, dynamic>> resetPassword(String newPassword, String confirmPassword) async {
    try {
      final response = await _dio.post(
        _resetPasswordEndpoint,
        data: {
          'new_password': newPassword,
          'confirm_password': confirmPassword,
          // Add other required fields by your API, e.g., 'token', 'email'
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







// 1. Provider for ApiService (a simple immutable class)
// This is a normal Provider, not a ChangeNotifierProvider, as ApiService itself doesn't change.
final apiServiceProvider = Provider<ApiServiceReset>((ref) {
  return ApiServiceReset();
});

// 2. State for the Reset Password Notifier
class ResetPasswordState {
  final bool isSubmitting;
  final String? message;
  final bool? isSuccess; // null until an operation completes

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
      message: message, // Allow null to clear message
      isSuccess: isSuccess, // Allow null to clear success status
    );
  }
}

class ResetPasswordNotifier extends StateNotifier<ResetPasswordState> {
  final ApiServiceReset _apiService;

  ResetPasswordNotifier(this._apiService) : super(ResetPasswordState());

  void resetMessage() {
    state = state.copyWith(message: null, isSuccess: null);
  }

  Future<void> submitPasswordReset(String newPassword, String confirmPassword) async {
    state = state.copyWith(isSubmitting: true, message: null, isSuccess: null); // Start submitting

    try {
      final result = await _apiService.resetPassword(newPassword, confirmPassword);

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

// 4. StateNotifierProvider to expose the ResetPasswordNotifier
final resetPasswordNotifierProvider =
StateNotifierProvider<ResetPasswordNotifier, ResetPasswordState>((ref) {
  final apiService = ref.read(apiServiceProvider); // Get ApiService from its provider
  return ResetPasswordNotifier(apiService);
});