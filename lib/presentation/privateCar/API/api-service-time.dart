import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import
import '../../../app/constants.dart'; // Assuming Constants.baseUrl is defined here

class ApiServices {

  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(PrettyDioLogger( // Pretty Dio Logger added here
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
  ));

  static const String _tokenKey = 'client_token'; // Key for the client token

  // Helper method to retrieve the token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }


  final String _activeSubscriptionsEndpoint = '${Constants.baseUrl1}/client/subscriptions/car';


  ApiServices() {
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
/////////////////////////////////////////////////////




  Future<String> fetchPrivUpcomingRideTime(String ID) async {

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    // Get the current date and time
    final now = DateTime.now();
    // Format the current date to 'yyyy-MM-dd HH:mm:ss'
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final String rescheduleActiveSubscriptionsEndpoint = '${Constants.baseUrl1}/client/subscriptions/car/rides/$ID/upcoming?current_date=$formattedDate';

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
















//////////////////////////////////////////////////////////



//   Future<String> fetchUpcomingRideTime(String subscriptionCode) async {
//
//     final token = await _getToken();
//     if (token == null || token.isEmpty) {
//       throw Exception('Authentication token not found. Please log in.');
//     }
//
//     final String rescheduleActiveSubscriptionsEndpoint = '${Constants.baseUrl1}/client/subscriptions/university/rides/';
//
//     try {
//
//       final response = await _dio.get(rescheduleActiveSubscriptionsEndpoint,   options: Options(
//         headers: {
//           'Authorization': 'Bearer $token', // Add the Authorization header
//         },
//       ),);
//
//       if (response.statusCode == 200) {
//         final Map<String, dynamic> responseData = response.data;
//
//
//         final Map<String, dynamic>? dataWrapper = responseData['data'];
//         final List<dynamic>? subscriptionsList = dataWrapper?['subscriptions'];
//
//         if (subscriptionsList != null && subscriptionsList.isNotEmpty) {
//
//           final Map<String, dynamic>? targetSubscription = subscriptionsList.firstWhere(
//                 (sub) => sub['code'] == subscriptionCode,
//             orElse: () => null, // Return null if no matching subscription is found
//           );
//
//           if (targetSubscription != null && targetSubscription.containsKey('time')) {
//             final List<dynamic>? times = targetSubscription['time'];
//
//             if (times != null && times.isNotEmpty) {
//
//               final Map<String, dynamic>? timeEntryForAddressId2 = times.firstWhere(
//                     (timeMap) => timeMap['address_id'] == 2, // Changed back to 2
//                 orElse: () => null, // Return null if no entry with address_id 2 is found
//               );
//
//               if (timeEntryForAddressId2 != null) {
//                 final String? dateTimeString = timeEntryForAddressId2['time'] as String?;
//
//                 if (dateTimeString != null && dateTimeString.isNotEmpty) {
//                   // Parse the full date-time string.
//                   final DateTime parsedDateTime = DateTime.parse(dateTimeString);
//
//                   // Format to only show the clock time (e.g., "04:00 PM").
//                   return DateFormat('hh:mm a').format(parsedDateTime);
//                 }
//               }
//             }
//           }
//         }
//         return 'Time not available';
//       } else {
//         // API returned a non-200 status code.
//         throw DioException(
//           requestOptions: response.requestOptions,
//           response: response,
//           message: 'API error: ${response.statusCode}',
//         );
//       }
//     } on DioException catch (e) {
//       // Handle Dio-specific errors like network issues or server responses with errors.
//       if (e.response != null) {
//         print('DioError: Server responded with status ${e.response?.statusCode} and data: ${e.response?.data}');
//         return 'Server error: ${e.response?.statusCode}'; // Return a user-friendly server error message.
//       } else {
//         print('DioError: Network or request error: ${e.message}');
//         return 'Network error: ${e.message}'; // Return a user-friendly network error message.
//       }
//     } catch (e) {
//       // Catch any other unexpected errors during parsing or execution.
//       print('An unexpected error occurred: $e');
//       return 'Failed to get time due to unexpected error.'; // Generic error message for other exceptions.
//     }
//   }



//////////////////////////////////////////////////////////////////


  Future<Map<String, dynamic>> fetchAllSubscriptions({required int status}) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    // Append the status as a query parameter to the URL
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
    } on DioException catch (e) {
      // Handle errors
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
        '${Constants.baseUrl1}/client/subscriptions/car/$ID/cancel', // Update this endpoint as needed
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
        return true; // Cancellation successful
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
/////////////////////////////////////////////////////////////////////////////////////////////////////
  Future<bool> cancelUpcomingRide(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/car/rides/$ID/cancel', // Update this endpoint as needed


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









//////////////////////////////////////////////////////////////////////////////////////////////////
  Future<List<String>> fetchAvailableRescheduleTimes(String ID) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
///client/subscriptions/university/routes/$ID

    final String availableTimesEndpoint = '${Constants.baseUrl1}/client/subscriptions/car/rides/$ID/active';

    try {
      final response = await _dio.get(
        availableTimesEndpoint,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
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
  Future<bool> rescheduleRide(String subscriptionId, DateTime newRideTime) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }


    final String rescheduleEndpoint = '${Constants.baseUrl1}/client/subscriptions/car/rides/$subscriptionId/reschedule';

    try {
      final String formattedTime = DateFormat('HH:mm:ss').format(newRideTime);

      final response = await _dio.post(
        rescheduleEndpoint,
        data: {
          // 'subscription_id': subscriptionId,
          'time': formattedTime, // Make sure this key is 'time'
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return true; // Rescheduling successful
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
        '${Constants.baseUrl1}/client/subscriptions/university/$ID/cancel', // Update this endpoint as needed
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
        return true; // Cancellation successful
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














}