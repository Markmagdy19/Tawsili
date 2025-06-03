import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../app/constants.dart';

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
  final Dio _dio;

  ApiService(this._dio);
  Future<Response> submitProfile(dynamic profileData) async {
    try {
      final response = await _dio.put(
        '${Constants.baseUrl}/v1/auth/client/edit_profile',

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