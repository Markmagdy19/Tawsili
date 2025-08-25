import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../app/constants.dart';
import '../../domain/models/school_bus_subscription/subscription.dart';
import '../resources/language/language_notifier.dart';

final dioProvider = Provider((ref) => Dio(
  BaseOptions(
    baseUrl: Constants.baseUrl1,
    followRedirects: true,
    maxRedirects: 5,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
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
)));

final subscriptionCodeProvider =
StateNotifierProvider<SubscriptionCodeNotifier, SubscriptionCodeState>(
      (ref) => SubscriptionCodeNotifier(ref.read(dioProvider), ref),
);

class SubscriptionCodeState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final String? responseMessage;
  final Subscription? subscriptionDetails;

  SubscriptionCodeState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.responseMessage,
    this.subscriptionDetails,
  });

  SubscriptionCodeState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    String? responseMessage,
    Subscription? subscriptionDetails,
  }) {
    return SubscriptionCodeState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
      responseMessage: responseMessage ?? this.responseMessage,
      subscriptionDetails: subscriptionDetails ?? this.subscriptionDetails,
    );
  }
}

class SubscriptionCodeNotifier extends StateNotifier<SubscriptionCodeState> {
  final Dio _dio;
  final Ref _ref;

  static const String _tokenKey = 'client_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  SubscriptionCodeNotifier(this._dio, this._ref) : super(SubscriptionCodeState());

  Future<void> submitCode(String code) async {
    state = state.copyWith(isLoading: true, error: null, responseMessage: null);

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Authentication token not found. Please log in.',
        subscriptionDetails: null,
      );
      return;
    }

    final currentLocale = _ref.read(localeProvider);
    final languageCode = currentLocale.languageCode;

    try {
      final response = await _dio.post(
        "${Constants.baseUrl1}/client/subscriptions/school/submit",
        data: {"code": code},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode,
          },
        ),
      );

      final statusCode = response.statusCode;
      final message = response.data['message'] ?? "No message provided";

      print("🟢 Status Code: $statusCode");
      print("🟢 Message: $message");
      print("Full API Response: ${response.data}");

      if (statusCode == 200 && response.data['status'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool("school_tracking_enabled", true);

        final subscription = Subscription.fromJson(
            response.data['data']['subscription']);

        state = state.copyWith(
          isLoading: false,
          isSuccess: true,
          responseMessage: message,
          subscriptionDetails: subscription,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: message,
          responseMessage: message,
          subscriptionDetails: null,
        );
      }
    } on DioException catch (e) {
      String errorMessage = "An error occurred. Please try again.";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ??
            'Server error: ${e.response?.statusCode}';
        print("❌ DioError Response Data: ${e.response?.data}");
        print("❌ DioError Status Code: ${e.response?.statusCode}");
      } else {
        errorMessage = "Network error: ${e.message}";
      }
      print("❌ DioError: $e");
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        subscriptionDetails: null,
      );
    } catch (e) {
      print("❌ Generic Error: ${e.toString()}");
      state = state.copyWith(
        isLoading: false,
        error: "An unexpected error occurred.",
        subscriptionDetails: null,
      );
    }
  }
  ///////////////////////////////////////////////////////////////////////////////////





  Future<Subscription> fetchSubscriptionDetails(String schoolID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final currentLocale = _ref.read(localeProvider);
    final languageCode = currentLocale.languageCode;

    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/school/$schoolID',
        options: Options(
          headers: {'Authorization': 'Bearer $token', 'Accept-language': languageCode},
        ),
      );

      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        if (jsonResponse['data'] != null) {
          return Subscription.fromJson(jsonResponse['data']);
        } else {
          throw Exception('Subscription data is null.');
        }
      } else {
        throw Exception(
            'Failed to load subscription details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load subscription details: $e');
    }
  }














//////////////////////////////////////////////////////////////////////////////////////////
  Future<bool> verifySubscriptionCode(String code) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        error: 'Authentication token not found. Please log in.',
        subscriptionDetails: null,
      );
      return false;
    }

    final currentLocale = _ref.read(localeProvider);
    final languageCode = currentLocale.languageCode;

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/school/submit',
        data: {'code': code},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode,
          },
        ),
      );

      final statusCode = response.statusCode;
      final message = response.data['message'] ?? 'No message';

      print("🔍 Status Code: $statusCode");
      print("🔍 Message: $message");
      print("Full API Response (verify): ${response.data}");

      if (response.statusCode == 201 && response.data['status'] == true) {
        final subscription = Subscription.fromJson(
            response.data['data']['subscription']);
        state = state.copyWith(subscriptionDetails: subscription);
        return true;
      } else {
        state = state.copyWith(
          error: message,
          subscriptionDetails: null,
        );
        return false;
      }
    } on DioException catch (e) {
      String errorMessage = "Network or server error.";
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ??
            'Server error: ${e.response?.statusCode}';
        print('❌ DioError Response Data (verify): ${e.response?.data}');
        print('❌ DioError Status Code (verify): ${e.response?.statusCode}');
      } else {
        errorMessage = "Network error: ${e.message}";
      }
      print('❌ Error verifying code (DioError): $e');
      state = state.copyWith(
        error: errorMessage,
        subscriptionDetails: null,
      );
      return false;
    } catch (e) {
      print('❌ Generic Error verifying code: ${e.toString()}');
      state = state.copyWith(
        error: "An unexpected error occurred during verification.",
        subscriptionDetails: null,
      );
      return false;
    }
  }


  Future<void> onSubmit(String userCode, BuildContext context,
      VoidCallback onSuccessNavigation) async {
    state = state.copyWith(isLoading: true, error: null, responseMessage: null);

    bool isValid = await verifySubscriptionCode(userCode);

    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("school_tracking_enabled", true);

      state = state.copyWith(isLoading: false, isSuccess: true, error: null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Code verified successfully")),
      );
      onSuccessNavigation();
    } else {
      state = state.copyWith(isLoading: false, isSuccess: false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
            "❌ ${state.error ?? 'Invalid or expired subscription code'}")),
      );
    }
  }


  Future<bool> isTrackingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("school_tracking_enabled") ?? false;
  }


  final String _activeSubscriptionsEndpoint = '${Constants.baseUrl1}/client/subscriptions/school';


  Future<Map<String, dynamic>> fetchAllSchoolSubscriptions() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final currentLocale = _ref.read(localeProvider);
    final languageCode = currentLocale.languageCode;

    try {
      final response = await _dio.get(
        _activeSubscriptionsEndpoint,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode,
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      rethrow;
    }
  }

  // New method to handle ride cancellation
  Future<void> cancelSchoolBusRide(int rideId) async {
    state = state.copyWith(isLoading: true, error: null);
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Authentication token not found. Please log in.',
      );
      return;
    }
    final currentLocale = _ref.read(localeProvider);
    final languageCode = currentLocale.languageCode;
    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/cancel-ride/$rideId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode,
          },
        ),
      );
      if (response.statusCode == 200) {
        state = state.copyWith(isLoading: false, isSuccess: true);
      } else {
        state = state.copyWith(
          isLoading: false,
          isSuccess: false,
          error: response.data['message'] ?? 'Failed to cancel the ride.',
        );
      }
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isSuccess: false,
        error: e.response?.data['message'] ?? 'Network error.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isSuccess: false,
        error: 'An unexpected error occurred.',
      );
    }
  }

  ////////////////////////////////////////////////////////////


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





}