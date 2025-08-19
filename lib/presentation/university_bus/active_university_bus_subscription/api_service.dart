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
        'Accept-language': 'en'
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



  Future<String> fetchUpcomingRideTime(String subscriptionCode, String universityId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      // The endpoint now correctly uses the subscription ID (as universityId)
      final response = await _dio.get(_getActiveSubscriptionsEndpoint(universityId),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-language': 'en'
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;

        // The 'data' field is now the subscription object itself.
        final Map<String, dynamic>? subscription = responseData['data'];

        // Check if the subscription object is not null and has the correct code.
        if (subscription != null && subscription['code'] == subscriptionCode) {
          if (subscription.containsKey('time')) {
            final List<dynamic>? times = subscription['time'];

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

  ///////////////////////////////////////////////


  Future<bool> cancelUniBusUpcomingRide(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/rides/$ID/cancel', // Update this endpoint as needed


        data: {
          'subscription_ID': ID,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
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


  ////////////////////////////////////////////////////////////////////





















////////////////////////////////////////////////////////////////////////////////////////
  Future<void> rescheduleRide(String rideId, String time) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/rides/$rideId/reschedule',
        data: {'pick_up_time': time},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException catch (e) {
      // Catch Dio-specific errors to extract the server's response message
      if (e.response != null && e.response?.data != null && e.response?.data['message'] != null) {
        throw Exception(e.response?.data['message']);
      } else {
        throw Exception('Failed to reschedule ride: ${e.message}');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }







  //////////////////////////////////////////////////////

  /////////////////////////////////////////////////////




  Future<String> fetchUniUpcomingRideTime(String ID) async {

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    // Get the current date and time
    final now = DateTime.now();
    // Format the current date to 'yyyy-MM-dd HH:mm:ss'
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final String rescheduleActiveSubscriptionsEndpoint = '${Constants.baseUrl1}/client/subscriptions/university/rides/$ID/upcoming?current_date=$formattedDate';
    try {

      final response = await _dio.get(rescheduleActiveSubscriptionsEndpoint,   options: Options(
        headers: {
          'Authorization': 'Bearer $token', // Add the Authorization header
        },
      ),);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;


        final Map<String, dynamic>? dataWrapper = responseData['data'];
        final List<dynamic>? subscriptionsList = dataWrapper?['subscriptions'];

        if (subscriptionsList != null && subscriptionsList.isNotEmpty) {

          final Map<String, dynamic>? targetSubscription = subscriptionsList.firstWhere(
                (sub) => sub['Id'] == ID,
            orElse: () => null, // Return null if no matching subscription is found
          );

          if (targetSubscription != null && targetSubscription.containsKey('time')) {
            final List<dynamic>? times = targetSubscription['time'];

            if (times != null && times.isNotEmpty) {

              final Map<String, dynamic>? timeEntryForAddressId2 = times.firstWhere(
                    (timeMap) => timeMap['address_id'] == 2, // Changed back to 2
                orElse: () => null, // Return null if no entry with address_id 2 is found
              );

              if (timeEntryForAddressId2 != null) {
                final String? dateTimeString = timeEntryForAddressId2['time'] as String?;

                if (dateTimeString != null && dateTimeString.isNotEmpty) {
                  // Parse the full date-time string.
                  final DateTime parsedDateTime = DateTime.parse(dateTimeString);

                  // Format to only show the clock time (e.g., "04:00 PM").
                  return DateFormat('hh:mm a').format(parsedDateTime);
                }
              }
            }
          }
        }
        return '7:00 AM';
      } else {
        // API returned a non-200 status code.
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Handle Dio-specific errors like network issues or server responses with errors.
      if (e.response != null) {
        print('DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
        return 'Server error: ${e.response?.statusCode}'; // Return a user-friendly server error message.
      } else {
        print('DioError: Network or request error: ${e.message}');
        return 'Network error: ${e.message}'; // Return a user-friendly network error message.
      }
    } catch (e) {
      // Catch any other unexpected errors during parsing or execution.
      print('An unexpected error occurred: $e');
      return 'Failed to get time due to unexpected error.'; // Generic error message for other exceptions.
    }
  }


  ///////////////////////////////////////////////////////////////



}

class FetchUniBusApiServiceDetails {
  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-language': 'en'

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

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<UniSubscription> fetchSubscriptionDetails(String universityId) async {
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
            'Accept-language': 'en'

          },
        ),
      );

      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        if (jsonResponse['data'] != null) {
          return UniSubscription.fromJson(jsonResponse['data']);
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

  Future<void> cancelSubscription(String subscriptionId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/$subscriptionId/cancel',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-language': 'en'

          },
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to cancel subscription: ${response.statusCode}');
      }
      print('Subscription with ID $subscriptionId cancelled successfully.');
    } catch (e) {
      throw Exception('Failed to cancel subscription: $e');
    }
  }






  ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////























}