// Api-service.dart (for Notifications)

import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/constants.dart';
import '../../domain/models/Notification/model.dart';
// Make sure this path points to your language_notifier.dart file
import '../resources/language/language_notifier.dart';

// ADDED: Provider for the NotificationApiService
final notificationApiServiceProvider = Provider<NotificationApiService>((ref) {
  return NotificationApiService(ref);
});

class NotificationApiService {
  final Ref _ref; // ADDED: Riverpod reference
  late final Dio _dio;
  static const String _tokenKey = 'client_token';

  // MODIFIED: Constructor now accepts Ref to access other providers
  NotificationApiService(this._ref) {
    // Read the current language from the localeProvider
    final languageCode = _ref.read(localeProvider).languageCode;

    _dio = Dio(
      BaseOptions(
        baseUrl: Constants.baseUrl1,
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // The language code is now set once when the service is created
          'Accept-Language': languageCode,
        },
        connectTimeout: const Duration(seconds: 90),
        receiveTimeout: const Duration(seconds: 90),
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
  }

  // Helper method to get the token directly from SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<NotificationResponse> getNotifications({int page = 1}) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Client token is not set. Please log in.');
    }

    final String apiUrl = '/client/notifications?page=$page';
    try {
      final response = await _dio.get(
        apiUrl,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return NotificationResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode} - ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Network error while fetching notifications: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<void> updateNotificationSeenStatus(String notificationId) async {
    final token = await _getToken();
    if (token == null) {
      log('No token found.');
      throw Exception('Authentication token not found.');
    }

    try {
      final response = await _dio.post(
        '/client/notifications/mark-seen',
        data: {'notification_id': notificationId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200) {
        print('Notification $notificationId marked as seen successfully.');
      } else {
        throw Exception('Failed to mark notification as seen. Status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      String errorMessage = e.response?.data?['message'] ?? 'Network error';
      print('Error updating notification seen status: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      print('An unexpected error occurred while updating notification status: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // The retry logic can remain as is.
  Future<NotificationResponse> getNotificationsWithRetry({int page = 1, int retryCount = 2}) async {
    // ... no changes needed here ...
    DioException? lastError;
    for (int i = 0; i < retryCount; i++) {
      try {
        return await getNotifications(page: page);
      } on DioException catch (e) {
        lastError = e;
        await Future.delayed(Duration(seconds: 1 * (i + 1)));
      }
    }
    throw lastError ?? Exception('Failed after $retryCount attempts');
  }
}