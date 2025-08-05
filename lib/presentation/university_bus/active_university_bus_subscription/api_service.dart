import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../app/constants.dart';
import 'models.dart';


class ApiServicesUniBus {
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

  static const String _tokenKey = 'client_token';

  // Helper method to retrieve the token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Changed to a method that accepts universityId
  String _getActiveSubscriptionsEndpoint(String universityId) {
    return '${Constants.baseUrl1}/client/subscriptions/university/$universityId';
  }

  ApiServicesUniBus() {
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        request: true,
        requestHeader: true,
        responseHeader: true,
      ),
    );
  }


  Future<String> fetchUpcomingRideTime(String subscriptionCode, String universityId) async { // Added universityId parameter

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      // Corrected: Changed _dio.post to _dio.get
      final response = await _dio.get(_getActiveSubscriptionsEndpoint(universityId),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;

        final Map<String, dynamic>? dataWrapper = responseData['data'];
        final List<dynamic>? subscriptionsList = dataWrapper?['subscriptions'];

        if (subscriptionsList != null && subscriptionsList.isNotEmpty) {
          final Map<String, dynamic>? targetSubscription = subscriptionsList.firstWhere(
                (sub) => sub['code'] == subscriptionCode,
            orElse: () => null,
          );

          if (targetSubscription != null && targetSubscription.containsKey('time')) {
            final List<dynamic>? times = targetSubscription['time'];

            if (times != null && times.isNotEmpty) {
              final Map<String, dynamic>? timeEntryForAddressId2 = times.firstWhere(
                    (timeMap) => timeMap['address_id'] == 2,
                orElse: () => null,
              );

              if (timeEntryForAddressId2 != null) {
                final String? dateTimeString = timeEntryForAddressId2['time'] as String?;

                if (dateTimeString != null && dateTimeString.isNotEmpty) {
                  final DateTime parsedDateTime = DateTime.parse(dateTimeString);
                  return DateFormat('hh:mm a').format(parsedDateTime);
                }
              }
            }
          }
        }
        return 'Time not available';
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
        return 'Server error: ${e.response?.statusCode}';
      } else {
        print('DioError: Network or request error: ${e.message}');
        return 'Network error: ${e.message}';
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
      return 'Failed to get time due to unexpected error.';
    }
  }
}

class FetchUniBusApiServiceDetails {

  Future<UniSubscription> fetchSubscriptionDetails(String universityId) async {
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

    const String _tokenKey = 'client_token';

    // Helper method to retrieve the token
    Future<String?> _getToken() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    }


    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/university/$universityId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),);

      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        final subscriptionResponse = SubscriptionResponse.fromJson(
            jsonResponse['data']); // Already corrected in a previous turn
        return subscriptionResponse.data.subscription;
      } else {
        throw Exception(
            'Failed to load subscription details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load subscription details: $e');
    }
  }
}