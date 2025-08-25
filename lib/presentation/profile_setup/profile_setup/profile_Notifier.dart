import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../app/constants.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

import '../../../domain/models/user.dart';
import '../../Authentication/Login/auth_service-login.dart';
// Make sure this import path is correct and points to where addressListProvider is defined
import '../../privateCar/PrivateCar_subscription/location-provider.dart';
import '../../privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  dio.interceptors.add(
    PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: false,
    ),
  );

  return dio;
});

// UpdateApiService: Handles all API calls related to profile updates
class UpdateApiService {
  final Dio _dio;
  static const String _tokenKey = 'client_token'; // Key for the client token

  UpdateApiService(this._dio) {
    _dio.options = BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-Language': 'en',
      },
    );
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Response> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? address,
    int? defaultPaymentMethod,
    File? profilePicture,
    String? gender,
    String? birthDate,
    String? preferredLanguage,
  }) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      FormData formData = FormData.fromMap({
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        if (address != null && address.isNotEmpty) 'address': address,
        if (defaultPaymentMethod != null) 'defaultPaymentMethod': defaultPaymentMethod,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        if (birthDate != null && birthDate.isNotEmpty) 'birthDate': birthDate,
        if (preferredLanguage != null && preferredLanguage.isNotEmpty) 'preferredLanguage': preferredLanguage,
        if (profilePicture != null)
          'profileImage': await MultipartFile.fromFile(
            profilePicture.path,
            filename: profilePicture.path.split('/').last,
          ),
      });

      _dio.options.headers['Content-Type'] = 'multipart/form-data';
      _dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await _dio.post(
        '${Constants.baseUrl1}/client/edit-profile',
        data: formData,
      );
      return response;
    } on DioException catch (e) {
      debugPrint('Dio error in UpdateApiService: $e');
      debugPrint('Response data: ${e.response?.data}');
      if (e.response != null && e.response!.data != null && e.response!.data is Map && e.response!.data.containsKey('message')) {
        throw e.response!.data['message'];
      }
      throw 'Failed to update profile: ${e.message}';
    } catch (e) {
      debugPrint('General error in UpdateApiService: $e');
      throw 'An unexpected error occurred: $e';
    }
  }

  Future<Response> deleteAddress({required String addressId}) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      _dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await _dio.delete(
        '${Constants.baseUrl1}/client/addresses/$addressId',
      );
      return response;
    } on DioException catch (e) {
      debugPrint('Dio error in UpdateApiService: $e');
      debugPrint('Response data: ${e.response?.data}');
      if (e.response != null && e.response!.data != null && e.response!.data is Map && e.response!.data.containsKey('message')) {
        throw e.response!.data['message'];
      }
      throw 'Failed to delete address: ${e.message}';
    } catch (e) {
      debugPrint('General error in UpdateApiService: $e');
      throw 'An unexpected error occurred: $e';
    }
  }

  // NEW: Method to update a specific address
  Future<Response> updateAddress({
    required String addressId,
    String? label,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    final token = await _getToken();
    if (token == null) throw Exception('Authentication token not found.');

    try {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      final response = await _dio.put(
        '${Constants.baseUrl1}/client/addresses/$addressId',
        data: {
          if (label != null) 'label': label,
          'address': address,
          'latitude': latitude,
          'longitude': longitude,
        },
      );
      return response;
    } on DioException catch (e) {
      debugPrint('Dio error in UpdateApiService (updateAddress): $e');
      debugPrint('Response data: ${e.response?.data}');
      if (e.response != null && e.response!.data != null && e.response!.data is Map && e.response!.data.containsKey('message')) {
        throw e.response!.data['message'];
      }
      throw 'Failed to update address: ${e.message}';
    } catch (e) {
      debugPrint('General error in UpdateApiService (updateAddress): $e');
      throw 'An unexpected error occurred: $e';
    }
  }
}


class ProfileUpdateState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final bool isSuccess;
  final int? statusCode;
  final String? statusMessage;
  final dynamic responseData;

  ProfileUpdateState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.isSuccess = false,
    this.statusCode,
    this.statusMessage,
    this.responseData,
  });

  ProfileUpdateState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    bool? isSuccess,
    int? statusCode,
    String? statusMessage,
    dynamic responseData,
  }) {
    return ProfileUpdateState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage,
      isSuccess: isSuccess ?? this.isSuccess,
      statusCode: statusCode ?? this.statusCode,
      statusMessage: statusMessage ?? this.statusMessage,
      responseData: responseData ?? this.responseData,
    );
  }
}

class ProfileUpdateNotifier extends StateNotifier<ProfileUpdateState> {
  final UpdateApiService _updateApiService;
  final Ref _ref;

  ProfileUpdateNotifier(this._updateApiService, this._ref) : super(ProfileUpdateState());

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? address,
    int? defaultPaymentMethod,
    File? profilePicture,
    String? gender,
    String? birthDate,
    String? preferredLanguage,
    double? addressLat,
    double? addressLng,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null, isSuccess: false, successMessage: null);

      final response = await _updateApiService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        address: address,
        defaultPaymentMethod: defaultPaymentMethod,
        profilePicture: profilePicture,
        gender: gender,
        birthDate: birthDate,
        preferredLanguage: preferredLanguage,
      );

      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        successMessage: 'Profile updated successfully!',
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        responseData: response.data,
      );

      if (address != null && address.isNotEmpty) {
        _ref.invalidate(addressListProvider);
      }
    } on DioException catch (e) {
      debugPrint('Dio error in ProfileUpdateNotifier: $e');
      debugPrint('Response data: ${e.response?.data}');
      String? errorMessage;
      if (e.response != null && e.response!.data != null && e.response!.data is Map && e.response!.data.containsKey('message')) {
        errorMessage = e.response!.data['message'];
      } else {
        errorMessage = e.message;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage ?? 'An unknown error occurred',
        statusCode: e.response?.statusCode,
        statusMessage: e.response?.statusMessage,
        responseData: e.response?.data,
      );
    } catch (e) {
      debugPrint('General error in ProfileUpdateNotifier: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> deleteAddress({required String addressId}) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null, isSuccess: false, successMessage: null);
      final response = await _updateApiService.deleteAddress(addressId: addressId);

      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        successMessage: 'Address deleted successfully!',
        statusCode: response.statusCode,
        statusMessage: response.statusMessage,
        responseData: response.data,
      );
      // Invalidate the address list provider upon successful deletion
      _ref.invalidate(addressListProvider);
    } on DioException catch (e) {
      debugPrint('Dio error in ProfileUpdateNotifier: $e');
      debugPrint('Response data: ${e.response?.data}');
      String? errorMessage;
      if (e.response != null && e.response!.data != null && e.response!.data is Map && e.response!.data.containsKey('message')) {
        errorMessage = e.response!.data['message'];
      } else {
        errorMessage = e.message;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage ?? 'An unknown error occurred',
        statusCode: e.response?.statusCode,
        statusMessage: e.response?.statusMessage,
        responseData: e.response?.data,
      );
    } catch (e) {
      debugPrint('General error in ProfileUpdateNotifier: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  void resetState() {
    state = ProfileUpdateState();
  }
}

// Riverpod Provider for UpdateApiService
final updateApiServiceProvider = Provider<UpdateApiService>((ref) {
  return UpdateApiService(ref.read(dioProvider));
});

// Riverpod Provider for ProfileUpdateNotifier
final profileUpdateNotifierProvider = StateNotifierProvider<ProfileUpdateNotifier, ProfileUpdateState>((ref) {
  final updateApiService = ref.watch(updateApiServiceProvider);
  return ProfileUpdateNotifier(updateApiService, ref);
});

// ... The rest of your file (UserApiService, etc.) remains the same ...

////////////////////////////////////////////////////////////////

class UserApiService {
  final Dio _dio;
  final AuthService _authService;

  UserApiService(this._dio, this._authService);

  Future<User> fetchUserProfile() async {
    try {
      final user = await _authService.getUserProfileFromLocal();
      if (user == null) {
        throw Exception('User profile not found locally. Please log in again.');
      }
      return user;
    } catch (e) {
      print('Error retrieving user profile from local storage: $e');
      throw Exception('Failed to load user profile: $e');
    }
  }

  Future<User> completeProfile({
    File? profilePicture,
    required bool enableNotifications,
    required String preferredLanguage,
  }) async {
    try {
      final String? token = await _authService.getToken();
      if (token == null) {
        throw Exception('Authentication token not found. Please log in again.');
      }

      FormData formData = FormData.fromMap({
        'enable_notifications': enableNotifications ? 1 : 0,
        'preferred_lang': preferredLanguage,
      });

      if (profilePicture != null) {
        formData.files.add(MapEntry(
          'profile_picture',
          await MultipartFile.fromFile(profilePicture.path, filename: profilePicture.path.split('/').last),
        ));
      }

      final response = await _dio.post(
        '${Constants.baseUrl1}/client/complete-profile',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception('Failed to complete profile: ${response.statusCode} ${response.statusMessage}');
      }
    } catch (e) {
      print('Error completing profile: $e');
      throw Exception('Failed to complete profile: $e');
    }
  }
}

final userApiServiceProvider = Provider<UserApiService>((ref) {
  final dio = ref.read(dioProvider);
  final authService = ref.read(authServiceProvider);
  return UserApiService(dio, authService);
});


// NEW: Notifier specifically for editing a single address
class EditAddressNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final UpdateApiService _apiService;

  EditAddressNotifier(this._ref, this._apiService) : super(const AsyncData(null));

  Future<void> updateAddress({
    required String addressId,
    required String newAddress,
    required double newLat,
    required double newLng,
  }) async {
    state = const AsyncLoading();
    try {
      await _apiService.updateAddress(
        addressId: addressId,
        address: newAddress,
        latitude: newLat,
        longitude: newLng,
      );

      // On success, invalidate the address list to force a refetch.
      // This is the key to refreshing the UI on the previous screen.
      _ref.invalidate(addressListProvider);

      state = const AsyncData(null); // Set state back to idle/success
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

// NEW: Provider for the new EditAddressNotifier
final editAddressNotifierProvider =
StateNotifierProvider<EditAddressNotifier, AsyncValue<void>>((ref) {
  final apiService = ref.watch(updateApiServiceProvider);
  return EditAddressNotifier(ref, apiService);
});