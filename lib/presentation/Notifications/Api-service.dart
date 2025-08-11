import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../app/constants.dart';
import '../../domain/models/Notification/model.dart';
import '../Authentication/Login/auth_service-login.dart';

class NotificationApiService {
  static final Dio _dio = Dio(BaseOptions(
    followRedirects: true,
    maxRedirects: 5,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    connectTimeout: const Duration(seconds: 90),
    receiveTimeout: const Duration(seconds: 90),
  ));

  final AuthService _authService;
  String? _clientToken;
  static const String _tokenKey = 'client_token';

  NotificationApiService(this._authService) {
    _initializeDio();
  }

  void _initializeDio() async {
    _clientToken = await _authService.getToken();
    _updateAuthorizationHeader();

    _dio.interceptors.clear();
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));
  }

  void _updateAuthorizationHeader() {
    if (_clientToken != null) {
      _dio.options.headers['Authorization'] = 'Bearer $_clientToken';
    } else {
      _dio.options.headers.remove('Authorization');
    }
    _dio.options.baseUrl = Constants.baseUrl1;
  }

  Future<void> _ensureTokenIsSet() async {
    if (_clientToken == null) {
      _clientToken = await _authService.getToken();
      if (_clientToken == null) {
        throw Exception('Client token is not set. Please log in or refresh token.');
      }
      _updateAuthorizationHeader();
    }
  }

  Future<NotificationResponse> getNotifications({int page = 1}) async {
    await _ensureTokenIsSet();
    final String apiUrl = '/client/notifications?page=$page'; // Using relative path
    try {
      final response = await _dio.get(apiUrl);

      if (response.statusCode == 200) {
        return NotificationResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode} - ${response.statusMessage}');
      }
    } on DioException catch (e) {
      // Re-throw with a more user-friendly message
      throw Exception('Network error while fetching notifications: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> updateNotificationSeenStatus(String notificationId) async {
    await _ensureTokenIsSet();

    try {
      final token = await getToken(); // Get the stored token
      if (token == null || token.isEmpty) {
        log('No token found for logout.');
        return;
      }

      final response = await _dio.post(
        '${Constants.baseUrl1}/client/notifications/mark-seen',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            // Note: 'Host' is typically handled by Dio automatically based on the URL.
            // If you explicitly need it, you can add it, but it's often redundant.
            // 'Host': Uri.parse(Constants.baseUrl1).host, // Example if you still need it
          },
        ),

        data: {
          'notification_id': notificationId,
        },
      );
      if (response.statusCode == 200) {
        print('Notification $notificationId marked as seen successfully.');
      } else {
        // This will be caught by the DioException handler but is good for clarity
        throw Exception('Failed to mark notification as seen. Status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      String errorMessage;
      if (e.response != null) {
        errorMessage = 'Server error (${e.response!.statusCode}): ${e.response!.data?['message'] ?? e.response!.statusMessage}';
      } else {
        errorMessage = 'Network error: Please check your connection. (${e.type})';
      }
      print('Error updating notification seen status: $errorMessage');
      throw Exception(errorMessage); // Re-throw the formatted error
    } catch (e) {
      print('An unexpected error occurred while updating notification status: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // The retry logic can remain as is.
  Future<NotificationResponse> getNotificationsWithRetry({int page = 1, int retryCount = 2}) async {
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