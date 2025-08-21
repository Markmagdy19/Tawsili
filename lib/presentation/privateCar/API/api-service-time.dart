import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'package:intl/intl.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/constants.dart';

import '../../resources/language/language_notifier.dart';


class LanguageInterceptor extends Interceptor {
  final Ref _ref;

  LanguageInterceptor(this._ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Read the current locale from your language provider.
    final locale = _ref.read(localeProvider);
    // Add the language code to the 'Accept-Language' header.
    options.headers['Accept-Language'] = locale.languageCode;
    print('LanguageInterceptor: Added "Accept-Language: ${locale.languageCode}" to header.');
    super.onRequest(options, handler);
  }
}

// 2. A Riverpod provider to create and configure the Dio instance.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Add the custom language interceptor.
  dio.interceptors.add(LanguageInterceptor(ref));

  // Add the pretty logger for debugging API calls.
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

// 3. A Riverpod provider for your ApiServices class.
final apiServicesProvider = Provider<ApiServices>((ref) {
  // Watch the dioProvider to get the configured Dio instance.
  final dio = ref.watch(dioProvider);
  // Pass the Dio instance to ApiServices.
  return ApiServices(dio);
});


class ApiServices {
  // ApiServices now depends on an external Dio instance.
  final Dio _dio;
  ApiServices(this._dio); // Constructor updated for dependency injection.

  static const String _tokenKey = 'client_token';

  // Helper method to retrieve the token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  final String _activeSubscriptionsEndpoint = '${Constants.baseUrl1}/client/subscriptions/car';

  /////////////////////////////////////////////////////

  Future<List<Map<String, dynamic>>> fetchPrivUpcomingRideTime(String id) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final String upcomingRidesEndpoint =
        '${Constants.baseUrl1}/client/subscriptions/car/rides/$id/upcoming?current_date=$formattedDate';

    try {
      final response = await _dio.get(
        upcomingRidesEndpoint,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;

        if (responseData['status'] == true && responseData['data'] != null) {
          final List<dynamic>? rides = responseData['data']['upcoming_rides'];
          if (rides != null && rides.isNotEmpty) {
            return List<Map<String, dynamic>>.from(rides);
          }
        }
        return [];
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print(
            'DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
      } else {
        print('DioError: Network or request error: ${e.message}');
      }
      return [];
    } catch (e) {
      print('An unexpected error occurred: $e');
      return [];
    }
  }

  //////////////////////////////////////////////////////////

  Future<Map<String, dynamic>> fetchAllSubscriptions({required int status}) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final url = '$_activeSubscriptionsEndpoint?status=$status';

    try {
      final response = await _dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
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
    } on DioException {
      rethrow;
    }
  }

  ///////////////////////////////////////////////////////////////

  Future<bool> cancelSubscription(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/car/$ID/cancel',
        data: {'subscription_ID': ID},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      if (e.response != null) {
        print('DioError: Server responded with status ${e.response?.statusCode}');
        throw Exception('Server error: ${e.response?.statusCode}');
      } else {
        print('DioError: Network or request error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('Failed to cancel subscription');
    }
  }

  /////////////////////////////////////////////////////////////////////////////////////////////////////

  Future<bool> cancelUpcomingRide(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/car/rides/$ID/cancel',
        data: {'subscription_ID': ID},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      if (e.response != null) {
        print('DioError: Server responded with status ${e.response?.statusCode}');
        throw Exception('Server error: ${e.response?.statusCode}');
      } else {
        print('DioError: Network or request error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('Failed to cancel subscription');
    }
  }

  //////////////////////////////////////////////////////////////////////////////////////////////////

  Future<List<String>> fetchPrivRideDetails(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final String availableTimesEndpoint =
        '${Constants.baseUrl1}/client/subscriptions/car/rides/$ID/active';

    try {
      final response = await _dio.get(
        availableTimesEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = response.data['data']['available_times'];
        return List<String>.from(responseData);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('DioError: ${e.message}');
      throw Exception('Failed to fetch available times. Please try again later.');
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('An unexpected error occurred.');
    }
  }

  ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

  Future<bool> rescheduleRide(String rideId, DateTime newRideTime) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    final String rescheduleEndpoint =
        '${Constants.baseUrl1}/client/subscriptions/car/rides/$rideId/reschedule';

    try {
      final String formattedTime = DateFormat('HH:mm:ss').format(newRideTime);
      final response = await _dio.post(
        rescheduleEndpoint,
        data: {'time': formattedTime},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      if (e.response != null) {
        print('DioError: Server responded with status ${e.response?.statusCode}');
        throw Exception('Server error: ${e.response?.statusCode}');
      } else {
        print('DioError: Network or request error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('Failed to reschedule ride');
    }
  }

  //////////////////////////////////////////////////////////////////////////////////

  Future<bool> cancelUniBusSubscription(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/$ID/cancel',
        data: {'subscription_ID': ID},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      if (e.response != null) {
        print('DioError: Server responded with status ${e.response?.statusCode}');
        throw Exception('Server error: ${e.response?.statusCode}');
      } else {
        print('DioError: Network or request error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('Failed to cancel subscription');
    }
  }
}

