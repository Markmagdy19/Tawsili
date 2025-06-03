// lib/providers/api_service.dart (or user_api_service.dart)
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/constants.dart';
import '../../../domain/models/user.dart';

class UserApiService {
  final Dio _dio;

  UserApiService(this._dio);

  Future<User> fetchUserProfile() async {
    try {
      final response = await _dio.post(
          '${Constants.baseUrl}/v1/auth/client/register',



        data: {},
      );

      print('--- API Response Debug Info ---');
      print('API Response Status: ${response.statusCode}');
      print('API Response Message: ${response.statusMessage}');
      print('Raw API data type: ${response.data.runtimeType}');
      print('Raw API data: ${response.data}'); // This will show the full JSON you provided
      print('-----------------------------');

      if (response.statusCode == 200) {
        // Safely check if 'data' and 'user' keys exist before accessing
        if (response.data is Map<String, dynamic> &&
            response.data.containsKey('data') &&
            response.data['data'] is Map<String, dynamic> &&
            response.data['data'].containsKey('user') &&
            response.data['data']['user'] is Map<String, dynamic>) {

          // Access the nested 'user' object for parsing
          final userData = response.data['data']['user'] as Map<String, dynamic>;
          return User.fromJson(userData);
        } else {
          throw Exception('API response data structure is unexpected. Missing "data" or "user" key within "data".');
        }
      } else {
        throw Exception('Failed to load user profile: ${response.statusCode} - ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioError: ${e.message}');
      if (e.response != null) {
        print('DioError Response Status: ${e.response!.statusCode}');
        print('DioError Response Data: ${e.response!.data}');
        print('DioError Response Headers: ${e.response!.headers}');
      }
      throw Exception('Failed to load user profile: ${e.message}');
    } catch (e) {
      print('General Error: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }
}

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',

    },
  ));
});

final userApiServiceProvider = Provider<UserApiService>((ref) {
  final dio = ref.read(dioProvider);
  return UserApiService(dio);
});

final userProfileProvider = FutureProvider<User>((ref) async {
  final userApiService = ref.read(userApiServiceProvider);
  return userApiService.fetchUserProfile();
});