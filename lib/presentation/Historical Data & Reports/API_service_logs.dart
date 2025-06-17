import 'package:dio/dio.dart';
import 'package:intl/intl.dart'; // Import for date formatting

import '../../app/constants.dart'; // Import your Constants file

class RideLog {
  final String planId;
  final String date;
  final String time;
  final String pickupLocation;
  final String status;
  final bool isCompleted;

  RideLog({
    required this.planId,
    required this.date,
    required this.time,
    required this.pickupLocation,
    required this.status,
    required this.isCompleted,
  });

  factory RideLog.fromJson(Map<String, dynamic> json) {
    // Parse date and time from 'subscription_date'
    DateTime subscriptionDateTime = DateTime.parse(json['subscription_date']);
    String formattedDate = DateFormat('MMMM d, yyyy').format(subscriptionDateTime); // e.g., June 11, 2025
    String formattedTime = DateFormat('h:mm a').format(subscriptionDateTime); // e.g., 8:30 AM

    String pickupLoc = 'N/A';
    if (json['addresses'] != null && json['addresses'] is List && json['addresses'].isNotEmpty) {
      pickupLoc = json['addresses'][0]['address'] ?? 'N/A';
    }


    String logStatus = 'Cancelled';
    bool logIsCompleted = false;


    return RideLog(
      planId: 'P.C. Plan # ID ${json['code'] ?? 'N/A'}', // Construct planId from 'code'
      date: formattedDate,
      time: formattedTime,
      pickupLocation: pickupLoc,
      status: logStatus,
      isCompleted: logIsCompleted,
    );
  }
}

class RideLogsApi {
  final Dio _dio = Dio(); // Initialize Dio instance

  // Method to fetch ride logs from the API
  Future<List<RideLog>> getRideLogs() async {
    try {
      // Make a GET request to the ride logs endpoint using Constants.baseUrl
      final response = await _dio.get(
        '${Constants.baseUrl}/v1/history/subscriptions?page&service_type_id&date_from&date_to',
      );

      // Check if the request was successful (status code 200)
      if (response.statusCode == 200) {
        // Access the 'data' object first, then the 'subscriptions' array within it
        final Map<String, dynamic> responseBody = response.data;

        if (responseBody.containsKey('data') && responseBody['data'].containsKey('subscriptions')) {
          final List<dynamic> subscriptionsData = responseBody['data']['subscriptions'];
          return subscriptionsData.map((json) => RideLog.fromJson(json)).toList();
        } else {
          throw Exception('API response structure is unexpected: Missing "data" or "subscriptions" key.');
        }
      } else {
        // Handle non-200 status codes
        throw Exception('Failed to load ride logs: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // Handle Dio-specific errors (e.g., network issues, timeouts)
      if (e.response != null) {
        // Server responded with an error status
        print('Dio error: ${e.response?.statusCode} - ${e.response?.statusMessage}');
        throw Exception('Server error: ${e.response?.statusMessage}');
      } else {
        // Request failed before receiving a response
        print('Dio error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      // Handle any other unexpected errors
      print('An unexpected error occurred: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }
}
