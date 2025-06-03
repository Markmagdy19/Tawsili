import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'api_service.dart'; // Corrected import for ApiService

// State for our profile update operation
class ProfileUpdateState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;
  final int? statusCode; // New: To store HTTP status code
  final String? statusMessage; // New: To store HTTP status message
  final dynamic responseData; // New: To store actual response data

  ProfileUpdateState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
    this.statusCode,
    this.statusMessage,
    this.responseData,
  });

  ProfileUpdateState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
    int? statusCode,
    String? statusMessage,
    dynamic responseData,
  }) {
    return ProfileUpdateState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
      statusCode: statusCode ?? this.statusCode,
      statusMessage: statusMessage ?? this.statusMessage,
      responseData: responseData ?? this.responseData,
    );
  }
}

// Notifier to manage the profile update state
class ProfileNotifier extends StateNotifier<ProfileUpdateState> {
  final ApiService _apiService;

  ProfileNotifier(this._apiService) : super(ProfileUpdateState());

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? address,
    int? defaultPaymentMethod,
  }) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      isSuccess: false,
      statusCode: null, // Reset previous response details
      statusMessage: null,
      responseData: null,
    );
    try {
      final response = await _apiService.updateProfile( // Capture the response
        fullName: fullName,
        email: email,
        phone: phone,
        address: address,
        defaultPaymentMethod: defaultPaymentMethod,
      );
      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        statusCode: response.statusCode, // Store status code
        statusMessage: response.statusMessage, // Store status message
        responseData: response.data, // Store response data
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void resetState() {
    state = ProfileUpdateState();
  }
}

// Providers for Riverpod
final dioProvider = Provider<Dio>((ref) => Dio());

final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});

final profileNotifierProvider =
StateNotifierProvider<ProfileNotifier, ProfileUpdateState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ProfileNotifier(apiService);
});