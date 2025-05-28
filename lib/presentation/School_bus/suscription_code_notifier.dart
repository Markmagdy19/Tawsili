import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/constants.dart';

// Provider setup
final dioProvider = Provider((ref) => Dio(BaseOptions(baseUrl: Constants.baseUrl)));

final subscriptionCodeProvider =
StateNotifierProvider<SubscriptionCodeNotifier, SubscriptionCodeState>(
      (ref) => SubscriptionCodeNotifier(ref.read(dioProvider)),
);

// State class
class SubscriptionCodeState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final String? responseMessage;

  SubscriptionCodeState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.responseMessage,
  });

  SubscriptionCodeState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    String? responseMessage,
  }) {
    return SubscriptionCodeState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
      responseMessage: responseMessage ?? this.responseMessage,
    );
  }
}

// Notifier
class SubscriptionCodeNotifier extends StateNotifier<SubscriptionCodeState> {
  final Dio _dio;

  SubscriptionCodeNotifier(this._dio) : super(SubscriptionCodeState());

  /// Full submit method with printing response status and message
  Future<void> submitCode(String code) async {
    state = state.copyWith(isLoading: true, error: null, responseMessage: null);

    try {
      final response = await _dio.post(
        "${Constants.baseUrl}/v1/school/verify-subscription-code",
        data: {"code": code},
      );

      final statusCode = response.statusCode;
      final message = response.data['message'] ?? "No message provided";

      print("🟢 Status Code: $statusCode");
      print("🟢 Message: $message");

      if (statusCode == 200 && response.data['valid'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool("school_tracking_enabled", true);

        state = state.copyWith(
          isLoading: false,
          isSuccess: true,
          responseMessage: message,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: "Invalid or expired code.",
          responseMessage: message,
        );
      }
    } catch (e) {
      print("❌ Error: $e");
      state = state.copyWith(
        isLoading: false,
        error: "An error occurred. Please try again.",
      );
    }
  }

  /// Separate reusable verification function
  Future<bool> verifySubscriptionCode(String code) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl}/v1/school/verify-subscription-code',
        data: {'code': code},
      );

      final statusCode = response.statusCode;
      final message = response.data['message'] ?? 'No message';

      print("🔍 Status Code: $statusCode");
      print("🔍 Message: $message");

      return response.statusCode == 200 && response.data['valid'] == true;
    } catch (e) {
      print('❌ Error verifying code: $e');
      return false;
    }
  }

  /// Call this from UI and pass context to show snackbar if needed
  Future<void> onSubmit(String userCode, BuildContext context) async {
    bool isValid = await verifySubscriptionCode(userCode);

    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("school_tracking_enabled", true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Code verified successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Invalid or expired subscription code")),
      );
    }
  }

  /// Used for tracking screen gating
  Future<bool> isTrackingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("school_tracking_enabled") ?? false;
  }
}
