import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../app/constants.dart';
import '../../domain/models/school_bus_subscription/subscription.dart';
import '../resources/language/language_notifier.dart';

const String _tokenKey = 'client_token';

class ApiService {
  final Dio _dio;
  final Ref _ref;

  // Private constructor
  ApiService._(this._dio, this._ref);

  // Factory constructor for singleton pattern
  static ApiService? _instance;
  factory ApiService(Dio dio, Ref ref) {
    _instance ??= ApiService._(dio, ref);
    return _instance!;
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Fetches subscription details for a given school ID.
  /// Throws an exception if the token is not found or the API call fails.
  Future<Subscription> fetchSubscriptionDetails(String schoolID) async {
    print("Dio instance used in API call: ${_dio.hashCode}"); // <-- ADD THIS

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      // Throw an exception to be caught by the FutureProvider.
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
      // Re-throw the error to be handled by the FutureProvider.
      throw Exception('Failed to load subscription details: $e');
    }
  }
}

final dioProvider = Provider<Dio>((ref) {
  print("✅ Dio provider with logger is being created!");
  final dio = Dio();
  print("Dio instance created in provider: ${dio.hashCode}");
  dio.interceptors.add(PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
  ));
  return dio;
});

final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio, ref);
});

// Provides the subscription details using the ApiService.
// `family` allows us to pass a `schoolId` argument.
final subscriptionDetailsProvider = FutureProvider.family<Subscription, String>((ref, schoolId) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.fetchSubscriptionDetails(schoolId);
});