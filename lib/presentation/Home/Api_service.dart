// Api_service.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/user.dart';
import '../Authentication/Login/auth_service-login.dart';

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

// (You can keep or remove subscribedPackagesProvider based on your needs)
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
  static const String _cancelSchoolBusRideUrl = '${Constants.baseUrl}/v1/subscription/client/school_bus/ride/1/cancel';
  static const String _recordAbsenceUrl = '${Constants.baseUrl}/v1/subscription/client/school_bus/1/absent';
  static final Dio _dio = Dio(); // Create a Dio instance

  // Method to directly fetch LoginResponse from the API
  static Future<LoginResponse> fetchLoginData(String phoneNumber, String password, {String? fcmToken, String? deviceName}) async {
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

  static Future<Map<String, dynamic>> cancelSchoolBusRide() async {
    try {
      final response = await _dio.post(_cancelSchoolBusRideUrl);
      return response.data;
    } on DioException catch (e) {
      if (e.response != null) {
        print('Error canceling school bus ride: ${e.response?.data}');
        throw Exception('Failed to cancel school bus ride: ${e.response?.data['message'] ?? e.message}');
      } else {
        print('Error sending cancel request: $e');
        throw Exception('Failed to cancel school bus ride: ${e.message}');
      }
    }
  }

  static Future<Map<String, dynamic>> recordChildAbsence(
      String absenceType, String childId) async {
    try {
      final response = await _dio.post(
        _recordAbsenceUrl,
        data: {
          'child_id': childId, // Assuming childId is needed
          'absence_type': absenceType, // 'all', 'pickup', or 'dropoff'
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