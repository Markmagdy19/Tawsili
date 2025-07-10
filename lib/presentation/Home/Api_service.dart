import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/user.dart';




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

    print('Error fetching subscribed packages: $e');
    rethrow; // Do not return dummy data
  }
});

class ApiService {
  static const String _apiUrl = '${Constants.baseUrl}/v1/auth/client/login';
  static const String _cancelSchoolBusRideUrl = '${Constants.baseUrl}/v1/subscription/client/school_bus/ride/1/cancel';
  static const String _recordAbsenceUrl = '${Constants.baseUrl}/v1/subscription/client/school_bus/1/absent'; // New API endpoint for absence

  static final Dio _dio = Dio(); // Create a Dio instance


  static Future<LoginResponse> fetchLoginData() async {
    try {

      final response = await _dio.post(
        _apiUrl,

      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load login data from API: ${response.statusCode}');
      }
    } on DioError catch (e) {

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

  // **New method for canceling school bus ride**
  static Future<Map<String, dynamic>> cancelSchoolBusRide() async {
    try {
      final response = await _dio.post(
        _cancelSchoolBusRideUrl,
        // If your cancellation API requires a body (e.g., ride ID), add it here:
        // data: {'ride_id': 'your_ride_id'},
      );

      if (response.statusCode == 200) {
        print('School bus ride cancellation response: ${response.data}');
        return response.data;
      } else {
        throw Exception('Failed to cancel school bus ride: ${response.statusCode}');
      }
    } on DioError catch (e) {
      if (e.response != null) {
        print('Dio error during school bus ride cancellation:');
        print('STATUS: ${e.response?.statusCode}');
        print('DATA: ${e.response?.data}');
        print('HEADERS: ${e.response?.headers}');
        throw Exception('API Error during cancellation: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('Error sending school bus cancellation request: ${e.message}');
        throw Exception('Network Error during cancellation: ${e.message}');
      }
    } catch (e) {
      print('Unexpected error canceling school bus ride: $e');
      rethrow;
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
    } on DioError catch (e) {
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