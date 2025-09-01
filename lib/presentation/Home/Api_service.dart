import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/user.dart';
import '../Authentication/Login/auth_service-login.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'card-model.dart';



class Service {
  final int id;
  final String type;

  Service({required this.id, required this.type});

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      type: json['type'],
    );
  }
}

class ServicesData {
  final List<Service> services;

  ServicesData({required this.services});

  factory ServicesData.fromJson(Map<String, dynamic> json) {
    var list = json['services'] as List;
    List<Service> servicesList = list.map((i) => Service.fromJson(i)).toList();
    return ServicesData(services: servicesList);
  }
}

class ServicesResponse {
  final String message;
  final bool status;
  final ServicesData data;

  ServicesResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory ServicesResponse.fromJson(Map<String, dynamic> json) {
    return ServicesResponse(
      message: json['message'],
      status: json['status'],
      data: ServicesData.fromJson(json['data']),
    );
  }
}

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

// Corrected provider to fetch and expose all subscription data from the API
final allSubscriptionsProvider = FutureProvider<Subscriptions>((ref) async {
  final authService = ref.watch(authServiceProvider);
  final token = await authService.getToken();

  if (token == null) {
    throw Exception('Authentication token not found. User not logged in.');
  }

  try {
    final userProfile = await authService.fetchUserFromApi(token);
    return userProfile.subscriptions;
  } catch (e) {
    throw Exception('Failed to fetch user subscriptions from API: $e');
  }
});

// Corrected provider to fetch and expose private car subscription data from the API
final subscribedPackagesProvider = FutureProvider<int>((ref) async {
  final authService = ref.watch(authServiceProvider);
  final token = await authService.getToken();

  if (token == null) {
    throw Exception('Authentication token not found. User not logged in.');
  }

  try {
    final userProfile = await authService.fetchUserFromApi(token);
    return userProfile.subscriptions.privateCar;
  } catch (e) {
    throw Exception('Failed to fetch private car subscriptions from API: $e');
  }
});


final upcomingRidesProvider = FutureProvider<List<Ride>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.fetchAllUpcomingRides();
});

final apiServiceProvider = Provider((ref) => ApiService());

class ApiService {
  static const String _apiUrl = '${Constants.baseUrl1}/client/auth/login';
  static const String _cancelSchoolBusRideUrl = '${Constants.baseUrl1}/client/subscriptions/school/rides/3/cancel';
  static const String _recordAbsenceUrl = '${Constants.baseUrl1}/v1/subscription/client/school_bus/1/absent';
  static const String _servicesUrl = '${Constants.baseUrl1}/client/services';
  static const String _upcomingRidesUrl = '${Constants.baseUrl1}/client/subscriptions/rides/upcoming';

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

  // Future<LoginResponse> fetchLoginData(String phoneNumber, String password, {String? fcmToken, String? deviceName}) async {
  //   try {
  //     final response = await _dio.post(
  //       _apiUrl,
  //       options: Options(
  //         headers: {
  //           'Content-Type': 'application/json',
  //           'Accept': 'application/json',
  //           'User-Agent': 'YourApp/1.0.0 (iOS/Android)',
  //           'Accept-Language': 'en-US,en;q=0.9',
  //         },
  //       ),
  //       data: {
  //         'phone': phoneNumber,
  //         'password': password,
  //         'fcm_token': fcmToken,
  //         'device_name': deviceName,
  //       },
  //     );
  //     if (response.statusCode == 200) {
  //       return LoginResponse.fromJson(response.data);
  //     } else {
  //       throw Exception('Failed to load login data from API: ${response.statusCode}');
  //     }
  //   } on DioException catch (e) {
  //     if (e.response != null) {
  //       print('Dio error:');
  //       print('STATUS: ${e.response?.statusCode}');
  //       print('DATA: ${e.response?.data}');
  //       print('HEADERS: ${e.response?.headers}');
  //       throw Exception('API Error: ${e.response?.statusCode} - ${e.response?.data}');
  //     } else {
  //       throw Exception('Network Error: ${e.message}');
  //     }
  //   }
  // }

  static const String _tokenKey = 'client_token';

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    log('Token saved to SharedPreferences: $token');

  }

  // Future<void> saveUserProfile(User user) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final userJson = user.toJson();
  //   await prefs.setString('userProfile', user.toString());
  //   log('User profile saved to SharedPreferences');
  // }

  Future<void> cancelSchoolBusRide(String rideId) async {

    final String cancelUrl =
        '${Constants.baseUrl1}/client/subscriptions/school/rides/$rideId/cancel';

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      if (token == null) {
        throw Exception('Authentication token not found.');
      }

      await _dio.post(
        cancelUrl, // Use the dynamic URL
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      log('School bus ride (ID: $rideId) cancellation successful.');
    } on DioException catch (e) {
      if (e.response != null) {
        log(
          'Dio error: ${e.response?.statusCode} - ${e.response?.data}',
        );
        throw Exception(
          'API Error: ${e.response?.statusCode} - ${e.response?.data}',
        );
      } else {
        log('Network Error: ${e.message}');
        throw Exception('Network Error: ${e.message}');
      }
    }
  }



  Future<List<Ride>> fetchAllUpcomingRides() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Authentication token not found.');
    }

    try {
      final response = await _dio.get(
        _upcomingRidesUrl,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        final ridesData = RidesData.fromJson(response.data['data']);
        return ridesData.rides;
      } else {
        log('Failed to fetch upcoming rides: ${response.statusCode}');
        return []; // Return empty list on failure
      }
    } on DioException catch (e) {
      log('Dio error fetching upcoming rides: ${e.message}');
      return []; // Return empty list on error
    } catch (e) {
      log('Unexpected error fetching upcoming rides: $e');
      return [];
    }
  }




  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }






  Future<List<Map<String, dynamic>>> fetchUpcomingRides(
      String subscriptionId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final String upcomingRidesEndpoint =
        '${Constants.baseUrl1}/client/subscriptions/school/rides/$subscriptionId/upcoming?current_date=$formattedDate';

    try {
      final response = await _dio.get(
        upcomingRidesEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        // Check for a success status and presence of data
        if (responseData['status'] == true && responseData['data'] != null) {
          final List<dynamic>? rides = responseData['data']['upcoming_rides'];
          if (rides != null && rides.isNotEmpty) {
            return List<Map<String, dynamic>>.from(rides);
          }
        }
        // Return an empty list if status is false or no rides are found
        return [];
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print(
          'DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
      return []; // Return an empty list on error
    } catch (e) {
      print('An unexpected error occurred: $e');
      return []; // Return an empty list for any other exception
    }
  }



















  Future<Map<String, dynamic>> recordChildAbsence(
      String absenceType,
      String childId,
      ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);

      if (token == null) {
        throw Exception('Authentication token not found.');
      }

      final response = await _dio.post(
        _recordAbsenceUrl,
        data: {
          'absence_type': absenceType,
          'child_id': childId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',

          },
        ),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        log('Child absence recorded successfully.');
        return {'status': true, 'message': 'Absence recorded successfully!'};
      } else {
        throw Exception('Failed to record absence: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        log(
          'Dio error recording absence: ${e.response?.statusCode} - ${e.response?.data}',
        );
        throw Exception(
          'API Error: ${e.response?.statusCode} - ${e.response?.data}',
        );
      } else {
        log('Network Error: ${e.message}');
        throw Exception('Network Error: ${e.message}');
      }
    }
  }



  // Future<List<Service>> fetchServices() async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final token = prefs.getString(_tokenKey);
  //
  //     if (token == null) {
  //       throw Exception('Authentication token not found.');
  //     }
  //
  //     final response = await _dio.get(
  //       _servicesUrl,
  //       options: Options(
  //         headers: {
  //           'Authorization': 'Bearer $token',
  //         },
  //       ),
  //     );
  //     if (response.statusCode == 200) {
  //       final servicesResponse = ServicesResponse.fromJson(response.data);
  //       return servicesResponse.data.services;
  //     } else {
  //       throw Exception('Failed to fetch services: ${response.statusCode}');
  //     }
  //   } on DioException catch (e) {
  //     if (e.response != null) {
  //       log(
  //         'Dio error fetching services: ${e.response?.statusCode} - ${e.response?.data}',
  //       );
  //       throw Exception(
  //         'API Error: ${e.response?.statusCode} - ${e.response?.data}',
  //       );
  //     } else {
  //       log('Network Error: ${e.message}');
  //       throw Exception('Network Error: ${e.message}');
  //     }
  //   }
  // }
}