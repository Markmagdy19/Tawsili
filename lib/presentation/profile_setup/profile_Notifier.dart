import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../app/constants.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));
});

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref.read(dioProvider));
});

class ApiService {
  final Dio _dio; // Removed direct initialization here

  static const String _tokenKey = 'client_token'; // Key for the client token

  ApiService(this._dio) { // Initialize _dio in the constructor
    _dio.options = BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-Language': 'en', // Added Accept-Language header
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

  // Helper method to retrieve the token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Response> submitProfile(dynamic profileData) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      final response = await _dio.put(
        '${Constants.baseUrl1}/client/edit-profile',
        data: profileData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final errorData = e.response!.data;

        if (statusCode == 404) {
          throw 'Endpoint not found. Please check the API URL';
        } else if (errorData is Map && errorData.containsKey('message')) {
          throw errorData['message'];
        } else {
          throw 'Server error: $statusCode';
        }
      } else {
        throw 'Network error: ${e.message}';
      }
    }
  }
}

class ProfileState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  ProfileState({
    this.isLoading = false,
    this.error,
    this.isSuccess = false,
  });

  ProfileState copyWith({
    bool? isLoading,
    String? error,
    bool? isSuccess,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Ref ref;

  ProfileNotifier(this.ref) : super(ProfileState());

  Future<void> submitProfile(Map<String, dynamic> profileData) async {
    try {
      state = state.copyWith(isLoading: true, error: null, isSuccess: false);

      dynamic dataToSend;
      if (profileData['profileImage'] != null) {
        dataToSend = FormData.fromMap({
          'firstName': profileData['firstName'],
          'lastName': profileData['lastName'],
          'email': profileData['email'],
          'phoneNumber': profileData['phoneNumber'],
          'gender': profileData['gender'],
          'birthDate': profileData['birthDate'],
          'preferredLanguage': profileData['preferredLanguage'],
          'profileImage': await MultipartFile.fromFile(
            profileData['profileImage'],
            filename: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        });
      } else {
        dataToSend = profileData;
      }

      await ref.read(apiServiceProvider).submitProfile(dataToSend);
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      if (e.toString().contains('404')) {
        debugPrint('API endpoint not found. Please check the URL');
      }
    }
  }

  void resetState() {
    state = ProfileState();
  }
}

final profileNotifierProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});