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
    connectTimeout: const Duration(seconds: 90), // Moved connectTimeout here
    receiveTimeout: const Duration(seconds: 90), // Moved receiveTimeout here
  ));

  final AuthService _authService;
  String? _clientToken;

  NotificationApiService(this._authService) {
    _initializeDio();
  }

  void setClientToken(String token) {
    _clientToken = token;
    _updateAuthorizationHeader(); // Update only the authorization header
  }

  void _initializeDio() async {
    _clientToken = await _authService.getToken();
    _updateAuthorizationHeader(); // Set initial authorization header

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
    // Set base URL here, as it's not part of the static Dio setup
    _dio.options.baseUrl = Constants.baseUrl1;
  }

  Future<NotificationResponse> getNotifications({int page = 1}) async {
    if (_clientToken == null) {
      _clientToken = await _authService.getToken();
      if (_clientToken == null) {
        throw Exception('Client token is not set. Please log in or refresh token.');
      }
      _updateAuthorizationHeader();
    }

    final String apiUrl = '${Constants.baseUrl1}/client/notifications?page=$page';
    try {
      final response = await _dio.get(apiUrl);

      if (response.statusCode == 200) {
        return NotificationResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode} - ${response.statusMessage}');
      }
    } on DioException catch (e) {
      String errorMessage;

      if (e.response != null) {
        errorMessage = 'Server responded with ${e.response!.statusCode}: ${e.response!.statusMessage}';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout. Please check your internet connection.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Server took too long to respond.';
      } else if (e.type == DioExceptionType.unknown) {
        errorMessage = 'Network error: Please check your internet connection.';
      } else {
        errorMessage = 'Network error: ${e.message}';
      }

      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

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