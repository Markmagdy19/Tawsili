import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../app/constants.dart';
import '../../domain/models/user.dart';

/// Model for the API response structure.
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

/// Model for the 'data' field within the API response.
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

/// Model for the 'subscriptions' field within the API response.
class Subscriptions {
  final int privateCar;
  final int universityBus;
  final int schoolBus;

  Subscriptions({
    required this.privateCar,
    required this.universityBus,
    required this.schoolBus,
  });

  factory Subscriptions.fromJson(Map<String, dynamic> json) {
    return Subscriptions(
      privateCar: json['private_car'],
      universityBus: json['university_bus'],
      schoolBus: json['school_bus'],
    );
  }
}



/// A provider that fetches the number of subscribed private car packages from the API.
final subscribedPackagesProvider = FutureProvider<int>((ref) async {
  try {
    final LoginResponse response = await ApiService.fetchLoginData();
    if (response.status) {
      return response.data.subscriptions.privateCar;
    } else {
      // If API returns success: false, throw an exception
      throw Exception('Failed to fetch subscribed packages: ${response.message}');
    }
  } catch (e) {
    // Rethrow any network or parsing errors to be handled by the UI (e.g., AsyncError)
    print('Error fetching subscribed packages: $e');
    rethrow; // Do not return dummy data
  }
});

class ApiService {
  static const String _apiUrl = '${Constants.baseUrl}/v1/auth/client/login';

  static final Dio _dio = Dio(); // Create a Dio instance


  static Future<LoginResponse> fetchLoginData() async {
    try {

      final response = await _dio.post(
        _apiUrl,
        // data: {'username': 'your_username', 'password': 'your_password'}, // Example if you need a request body
      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load login data from API: ${response.statusCode}');
      }
    } on DioError catch (e) {
      // Handle Dio errors (network issues, bad responses, etc.)
      if (e.response != null) {
        print('Dio error:');
        print('STATUS: ${e.response?.statusCode}');
        print('DATA: ${e.response?.data}');
        print('HEADERS: ${e.response?.headers}');
        throw Exception('API Error: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        // Something happened in setting up or sending the request that triggered an Error
        print('Error sending request: ${e.message}');
        throw Exception('Network Error: ${e.message}');
      }
    } catch (e) {
      // Catch any other unexpected errors
      print('Unexpected error fetching login data: $e');
      rethrow;
    }
  }
}
