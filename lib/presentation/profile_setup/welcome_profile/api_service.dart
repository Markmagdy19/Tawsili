// api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../../domain/models/user.dart';
import '../../Authentication/Login/auth_service-login.dart';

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
}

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

final userApiServiceProvider = Provider<UserApiService>((ref) {
  final dio = ref.read(dioProvider);
  final authService = ref.read(authServiceProvider);
  return UserApiService(dio, authService);
});

final userProfileProvider = FutureProvider<User>((ref) async {
  final userApiService = ref.read(userApiServiceProvider);
  return userApiService.fetchUserProfile();
});