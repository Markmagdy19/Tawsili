// profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../profile_Notifier.dart'; // Ensure this import points to the correct file containing ApiService and UpdateApiService

class ProfileUpdateState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;
  final int? statusCode;
  final String? statusMessage;
  final dynamic responseData;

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
  // We no longer need ApiService here if its only purpose was to provide Dio.
  // If ApiService has other methods ProfileNotifier uses, keep it.
  // For this fix, let's assume UpdateApiService is the primary API interaction here.
  final UpdateApiService _updateApiService; // Now directly inject UpdateApiService

  ProfileNotifier(this._updateApiService) : super(ProfileUpdateState()); // Constructor takes UpdateApiService directly

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? address,
    int? defaultPaymentMethod,
  }) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      isSuccess: false,
      statusCode: null,
      statusMessage: null,
      responseData: null,
    );
    try {
      final response = await _updateApiService.updateProfile( // Use the correctly initialized _updateApiService
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        address: address,
        defaultPaymentMethod: defaultPaymentMethod,
      );
      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        responseData: response.data,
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

final apiServiceProvider = Provider<UpdateApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return UpdateApiService(dio);
});

// New provider for UpdateApiService
final updateApiServiceProvider = Provider<UpdateApiService>((ref) {
  final dio = ref.watch(dioProvider); // Get the Dio instance from dioProvider
  return UpdateApiService(dio);
});

final profileNotifierProvider =
StateNotifierProvider<ProfileNotifier, ProfileUpdateState>((ref) {
  final updateApiService = ref.watch(updateApiServiceProvider); // Watch the new provider
  return ProfileNotifier(updateApiService); // Pass UpdateApiService directly
});