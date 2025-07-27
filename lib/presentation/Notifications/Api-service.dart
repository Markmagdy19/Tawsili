import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../app/constants.dart';
import '../../domain/models/Notification/model.dart';

class NotificationApiService {
  final Dio _dio = Dio();
  String? _clientToken;

  NotificationApiService() {
    _initializeDio();
  }

  void setClientToken(String token) {
    _clientToken = token;
    _initializeDio();
  }

  Future<bool> _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  void _initializeDio() {
    _dio.options = BaseOptions(
      baseUrl: Constants.baseUrl1,
      headers: {
        'Content-Type': 'application/json',
        'Host': Uri.parse(Constants.baseUrl1).host,
        'Accept': 'application/json',
        'Accept-Encoding': 'gzip, deflate, br',
        'Connection': 'keep-alive',
        'Accept-Language': 'en-US,en;q=0.9',
        if (_clientToken != null) 'Authorization': 'Bearer $_clientToken',
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    );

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

  Future<NotificationResponse> getNotifications({int page = 1}) async {
    if (!await _checkConnectivity()) {
      throw Exception('No internet connection available');
    }

    if (_clientToken == null) {
      throw Exception('Client token is not set. Please log in or refresh token.');
    }

    final String apiUrl = '/client/notifications?page=$page';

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