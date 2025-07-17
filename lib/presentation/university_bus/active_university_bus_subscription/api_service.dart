// api-service-time.dart (Updated)

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../app/constants.dart';
// Removed the conflicting import:
// import '../../../domain/models/school_bus_subscription/subscription.dart';
import 'models.dart'; // Assuming Constants.baseUrl is defined here

class ApiServicesUniBus {
  final Dio _dio = Dio();

  final String _activeSubscriptionsEndpoint = '${Constants.baseUrl}/v1/subscription/client/uni_bus';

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


  Future<String> fetchUpcomingRideTime(String subscriptionCode) async {
    try {

      final response = await _dio.post(_activeSubscriptionsEndpoint);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;


        final Map<String, dynamic>? dataWrapper = responseData['data'];
        final List<dynamic>? subscriptionsList = dataWrapper?['subscriptions'];

        if (subscriptionsList != null && subscriptionsList.isNotEmpty) {

          final Map<String, dynamic>? targetSubscription = subscriptionsList.firstWhere(
                (sub) => sub['code'] == subscriptionCode,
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
        return 'Time not available';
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
}
class FetchUniBusApiServiceDetails {

  Future<UniSubscription> fetchSubscriptionDetails() async {
    final Dio _dio = Dio();

    try {
      final response = await _dio.post(
          '${Constants.baseUrl}/v1/subscription/client/uni_bus');

      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        // Ensure SubscriptionResponse is from models.dart
        final subscriptionResponse = SubscriptionResponse.fromJson(
            jsonResponse);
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