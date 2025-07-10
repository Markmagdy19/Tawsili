import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/constants.dart';
import '../../domain/models/school_bus_subscription/subscription.dart';

final dioProvider = Provider((ref) => Dio(BaseOptions(baseUrl: Constants.baseUrl)));

final subscriptionCodeProvider =
StateNotifierProvider<SubscriptionCodeNotifier, SubscriptionCodeState>(
      (ref) => SubscriptionCodeNotifier(ref.read(dioProvider)),
);

class SubscriptionCodeState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final String? responseMessage;
  final Subscription? subscriptionDetails;

  SubscriptionCodeState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.responseMessage,
    this.subscriptionDetails,
  });

  SubscriptionCodeState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    String? responseMessage,
    Subscription? subscriptionDetails,
  }) {
    return SubscriptionCodeState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
      responseMessage: responseMessage ?? this.responseMessage,
      subscriptionDetails: subscriptionDetails ?? this.subscriptionDetails,
    );
  }
}

class SubscriptionCodeNotifier extends StateNotifier<SubscriptionCodeState> {
  final Dio _dio;

  SubscriptionCodeNotifier(this._dio) : super(SubscriptionCodeState());

  // This method is not currently used by onSubmit, but kept for completeness
  Future<void> submitCode(String code) async {
    state = state.copyWith(isLoading: true, error: null, responseMessage: null);

    try {
      final response = await _dio.post(
        "${Constants.baseUrl}/v1/subscription/client/school_bus",
        data: {"code": code},
      );

      final statusCode = response.statusCode;
      final message = response.data['message'] ?? "No message provided";

      print("🟢 Status Code: $statusCode");
      print("🟢 Message: $message");
      print("Full API Response: ${response.data}");

      if (statusCode == 200 && response.data['status'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool("school_tracking_enabled", true);

        // Parse and store the subscription details
        final subscription = Subscription.fromJson(response.data['data']['subscription']);

        state = state.copyWith(
          isLoading: false,
          isSuccess: true,
          responseMessage: message,
          subscriptionDetails: subscription, // Store the fetched details
        );
      } else {
        // Handle non-200 but successful API call (e.g., API returns 200 but status: false)
        state = state.copyWith(
          isLoading: false,
          error: message, // Use the message from the API response
          responseMessage: message,
          subscriptionDetails: null, // Clear details on error
        );
      }
    } on DioError catch (e) {
      // More detailed error handling for Dio errors
      String errorMessage = "An error occurred. Please try again.";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? 'Server error: ${e.response?.statusCode}';
        print("❌ DioError Response Data: ${e.response?.data}");
        print("❌ DioError Status Code: ${e.response?.statusCode}");
      } else {
        errorMessage = "Network error: ${e.message}";
      }
      print("❌ DioError: $e");
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        subscriptionDetails: null, // Clear details on error
      );
    } catch (e) {
      print("❌ Generic Error: ${e.toString()}"); // Changed this line
      state = state.copyWith(
        isLoading: false,
        error: "An unexpected error occurred.",
        subscriptionDetails: null, // Clear details on error
      );
    }
  }

  Future<bool> verifySubscriptionCode(String code) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl}/v1/subscription/client/school_bus',
        data: {'code': code},
      );

      final statusCode = response.statusCode;
      final message = response.data['message'] ?? 'No message';

      print("🔍 Status Code: $statusCode");
      print("🔍 Message: $message");
      print("Full API Response (verify): ${response.data}");

      // Ensure that if the status is true, we parse the details for later use
      if (response.statusCode == 200 && response.data['status'] == true) {
        final subscription = Subscription.fromJson(response.data['data']['subscription']);
        state = state.copyWith(subscriptionDetails: subscription); // Update state with details
        return true;
      } else {
        // API returned a non-true status, even if 200 OK
        state = state.copyWith(
          error: message,
          subscriptionDetails: null,
        );
        return false;
      }
    } on DioError catch (e) {
      String errorMessage = "Network or server error.";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? 'Server error: ${e.response?.statusCode}';
        print('❌ DioError Response Data (verify): ${e.response?.data}');
        print('❌ DioError Status Code (verify): ${e.response?.statusCode}');
      } else {
        errorMessage = "Network error: ${e.message}";
      }
      print('❌ Error verifying code (DioError): $e');
      state = state.copyWith(
        error: errorMessage,
        subscriptionDetails: null,
      );
      return false;
    } catch (e) {
      print('❌ Generic Error verifying code: ${e.toString()}'); // Changed this line
      state = state.copyWith(
        error: "An unexpected error occurred during verification.",
        subscriptionDetails: null,
      );
      return false;
    }
  }

  Future<void> onSubmit(String userCode, BuildContext context, VoidCallback onSuccessNavigation) async {
    state = state.copyWith(isLoading: true, error: null, responseMessage: null);

    bool isValid = await verifySubscriptionCode(userCode);

    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("school_tracking_enabled", true);

      // The subscriptionDetails should already be set by verifySubscriptionCode if successful
      state = state.copyWith(isLoading: false, isSuccess: true, error: null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Code verified successfully")),
      );
      onSuccessNavigation();
    } else {
      // If isValid is false, the error message would have been set by verifySubscriptionCode
      state = state.copyWith(isLoading: false, isSuccess: false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ ${state.error ?? 'Invalid or expired subscription code'}")),
      );
    }
  }

  Future<bool> isTrackingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("school_tracking_enabled") ?? false;
  }
}
