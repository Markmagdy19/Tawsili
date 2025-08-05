import 'dart:developer';

import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/user.dart';
import '../Authentication/Login/auth_service-login.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LoginResponse {
  final String message;
  final bool status;
  final LoginData data;

  LoginResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      message: json['message'],
      status: json['status'],
      data: LoginData.fromJson(json['data']),
    );
  }
}

class LoginData {
  final User user;
  final Subscriptions subscriptions;

  LoginData({
    required this.user,
    required this.subscriptions,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      user: User.fromJson(json['user']),
      subscriptions: Subscriptions.fromJson(json['subscriptions']),
    );
  }
}

// New provider to fetch and expose all subscription data
final allSubscriptionsProvider = FutureProvider<Subscriptions>((ref) async {
  // Access the AuthService to get the logged-in user's profile from local storage
  final authService = ref.watch(authServiceProvider);
  final User? userProfile = await authService.getUserProfileFromLocal();

  if (userProfile != null) {
    return userProfile.subscriptions;
  } else {
    // If no user profile is found (e.g., not logged in), throw an error or return a default
    throw Exception('User not logged in or subscriptions not available locally.');
  }
});

final subscribedPackagesProvider = FutureProvider<int>((ref) async {
  // Access the AuthService to get the logged-in user's profile from local storage
  final authService = ref.watch(authServiceProvider);
  final User? userProfile = await authService.getUserProfileFromLocal();

  if (userProfile != null) {
    return userProfile.subscriptions.privateCar;
  } else {
    // If no user profile is found, return a default or throw an error
    throw Exception('User not logged in or private car subscriptions not available locally.');
  }
});


class ApiService {
  static const String _apiUrl = '${Constants.baseUrl1}/client/auth/login';
  static const String _cancelSchoolBusRideUrl = '${Constants.baseUrl1}/client/subscriptions/school/rides/3/cancel';
  static const String _recordAbsenceUrl = '${Constants.baseUrl1}/v1/subscription/client/school_bus/1/absent';


  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
  ));


  // Method to directly fetch LoginResponse from the API
   Future<LoginResponse> fetchLoginData(String phoneNumber, String password, {String? fcmToken, String? deviceName}) async {
    try {
      final response = await _dio.post(
        _apiUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'User-Agent': 'YourApp/1.0.0 (iOS/Android)',
            'Accept-Language': 'en-US,en;q=0.9',
          },
        ),
        data: {
          'phone': phoneNumber,
          'password': password,
          'fcm_token': fcmToken,
          'device_name': deviceName,
        },
      );
      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load login data from API: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('Dio error:');
        print('STATUS: ${e.response?.statusCode}');
        print('DATA: ${e.response?.data}');
        print('HEADERS: ${e.response?.headers}');
        throw Exception('API Error: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        throw Exception('Network Error: ${e.message}');
      }
    }

  }
  static const String _tokenKey = 'client_token';

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    log('Token saved to SharedPreferences: $token');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }


  // Modify the method to include an authentication token.
// You might get this token from a secure storage helper class.
  Future<void> cancelSchoolBusRide() async {
    try {
      // Replace this with your actual method to get the token.
      final String? token = await getToken(); // Example
      if (token == null) {
        throw Exception("Authentication token not found.");
      }

      final response = await _dio.post(
        '/client/subscriptions/school/rides/3/cancel',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        // Success
        print('School bus ride cancelled successfully');
      } else {
        throw Exception('Failed to cancel school bus ride: ${response.statusCode}');
      }
    } on DioError catch (e) {
      // Handle Dio-specific errors
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthenticated: Please log in again.');
      }
      throw Exception('Error during API call: ${e.message}');
    } catch (e) {
      // Handle other exceptions
      throw Exception('An unexpected error occurred: $e');
    }
  }

   Future<Map<String, dynamic>> recordChildAbsence(
      String absenceType, String childId) async {
    try {
      final response = await _dio.post(
        _recordAbsenceUrl,
        data: {
          'child_id': childId,
          'absence_type': absenceType,
        },
      );

      if (response.statusCode == 200) {
        print('Absence recording response: ${response.data}');
        return response.data;
      } else {
        throw Exception(
            'Failed to record absence: ${response.statusCode} - ${response.data}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('Dio error during absence recording:');
        print('STATUS: ${e.response?.statusCode}');
        print('DATA: ${e.response?.data}');
        print('HEADERS: ${e.response?.headers}');
        throw Exception(
            'API Error during absence recording: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('Error sending absence recording request: ${e.message}');
        throw Exception('Network Error during absence recording: ${e.message}');
      }
    } catch (e) {
      print('Unexpected error recording absence: $e');
      rethrow;
    }
  }
}