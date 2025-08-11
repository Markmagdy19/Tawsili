import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import '../../app/constants.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import

class subscriptionHistorie {
  final String planId;
  final String date;
  final String time; // This is essentially pickUpTime
  final String pickupLocation;
  final String status;
  final bool isCompleted;
  final String? dropOffLocation;
  final String? pickUpTime;
  final String? dropOffTime;
  final String? driverName;
  final String? driverPictureUrl;
  final String? carPlate;
  final String? carDetails;
  final String? driverNotes;
  final String? complaints;
  final String? renewalDate; // Added renewalDate
  final List<String>? selectedDays; // Added selectedDays
  final double? paidAmount; // Added paidAmount

  subscriptionHistorie({
    required this.planId,
    required this.date,
    required this.time,
    required this.pickupLocation,
    required this.status,
    required this.isCompleted,
    this.dropOffLocation,
    this.pickUpTime,
    this.dropOffTime,
    this.driverName,
    this.driverPictureUrl,
    this.carPlate,
    this.carDetails,
    this.driverNotes,
    this.complaints,
    this.renewalDate, // Included in constructor
    this.selectedDays, // Included in constructor
    this.paidAmount,   // Included in constructor
  });

  factory subscriptionHistorie.fromJson(Map<String, dynamic> json) {
    // Parse date and time from 'subscription_date'
    DateTime subscriptionDateTime = DateTime.parse(json['subscription_date']);
    String formattedDate = DateFormat('MMMM d, yyyy').format(subscriptionDateTime); // e.g., June 11, 2025
    String formattedTime = DateFormat('h:mm a').format(subscriptionDateTime); // e.g., 8:30 AM

    String? renewalDateFormatted;
    if (json['renewal_date'] != null) {
      try {
        DateTime renewalDateTime = DateTime.parse(json['renewal_date']);
        renewalDateFormatted = DateFormat('MMMM d, yyyy').format(renewalDateTime);
      } catch (e) {
        // Handle parsing error if renewal_date is not in expected format
        renewalDateFormatted = null;
      }
    }

    String pickupLoc = 'N/A';
    String? dropOffLoc;
    if (json['addresses'] != null && json['addresses'] is List) {
      if (json['addresses'].isNotEmpty) {
        pickupLoc = json['addresses'][0]['address'] ?? 'N/A';
      }
      if (json['addresses'].length > 1) {
        dropOffLoc = json['addresses'][1]['address'] ?? null;
      }
    }

    String logStatus = 'Pending'; // Default
    bool logIsCompleted = false; // Default

    if (json.containsKey('status')) {
      logStatus = json['status'] ?? 'Unknown';
      logIsCompleted = (logStatus.toLowerCase() == 'completed' || logStatus.toLowerCase() == 'finished'); // More robust check
    }
    // If API provides a direct 'is_completed' field, prioritize it
    if (json.containsKey('is_completed') && json['is_completed'] is bool) {
      logIsCompleted = json['is_completed'];
    }

    // Extract Driver Details
    String? driverName;
    String? driverPictureUrl;
    if (json['driver'] != null && json['driver'] is Map) {
      driverName = json['driver']['name'] as String?;
      driverPictureUrl = json['driver']['profile_picture_url'] as String?;
    }

    // Extract Car Details
    String? carPlate;
    String? carDetails;
    if (json['car'] != null && json['car'] is Map) {
      carPlate = json['car']['plate_number'] as String?;
      String? make = json['car']['make'] as String?;
      String? model = json['car']['model'] as String?;
      String? color = json['car']['color'] as String?;
      carDetails = [color, make, model].whereType<String>().join(' ');
      if (carDetails.trim().isEmpty) carDetails = null;
    }

    // Extract other optional fields
    String? driverNotes = json['driver_notes'] as String?;
    String? complaints = json['user_complaints'] as String?; // Assuming this field name

    // Drop-off time could be a separate field in JSON
    String? apiDropOffTime = json['dropoff_date_time'] != null
        ? DateFormat('h:mm a').format(DateTime.parse(json['dropoff_date_time']))
        : null;

    // Extract selected days
    List<String>? selectedDaysList;
    if (json['selected_days'] != null && json['selected_days'] is List) {
      selectedDaysList = List<String>.from(json['selected_days']);
    }

    // Extract paid amount
    double? paidAmountValue;
    if (json['paid_amount'] != null) {
      if (json['paid_amount'] is num) {
        paidAmountValue = json['paid_amount'].toDouble();
      } else if (json['paid_amount'] is String) {
        paidAmountValue = double.tryParse(json['paid_amount']);
      }
    }

    return subscriptionHistorie(
      planId: 'P.C. Plan # ID ${json['code'] ?? 'N/A'}', // Construct planId from 'code'
      date: formattedDate,
      time: formattedTime, // This is pickup time as per previous logic
      pickupLocation: pickupLoc,
      status: logStatus,
      isCompleted: logIsCompleted,
      dropOffLocation: dropOffLoc,
      pickUpTime: formattedTime, // Using the same formattedTime as 'time'
      dropOffTime: apiDropOffTime, // Assuming a 'dropoff_date_time' field
      driverName: driverName,
      driverPictureUrl: driverPictureUrl,
      carPlate: carPlate,
      carDetails: carDetails,
      driverNotes: driverNotes,
      complaints: complaints,
      renewalDate: renewalDateFormatted, // Assign parsed renewal date
      selectedDays: selectedDaysList,   // Assign parsed selected days
      paidAmount: paidAmountValue,     // Assign parsed paid amount
    );
  }
}


///////////////////////////////////////////////////////////



class SubscriptionApi {
  // Initialize Dio instance with BaseOptions for headers and redirect handling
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

  // A simple mapping from service type string to ID (YOU NEED TO VERIFY THESE IDs WITH YOUR BACKEND)
  final Map<String, int> _serviceTypeToIdMap = {
    'Private Car': 1, // Example ID
    'University Bus': 2, // Example ID
    'School Bus': 3, // Example ID
    // Add other service types as needed
  };

  // Method to fetch ride logs from the API
  Future<List<subscriptionHistorie>> getRideLogs({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? serviceType, // This will be the string like 'Private Car'
    String? period, // 'Today', 'This Week', 'This Month'
  }) async {
    // Prepare query parameters
    Map<String, dynamic> queryParams = {};

    if (period != null) {
      DateTime now = DateTime.now();
      DateTime startDate;
      DateTime endDate = DateTime(now.year, now.month, now.day, 23, 59, 59); // End of today

      if (period == 'Today') {
        startDate = DateTime(now.year, now.month, now.day);
      } else if (period == 'This Week') {
        // Calculate start of the week (assuming Monday is the first day of the week)
        startDate = now.subtract(Duration(days: now.weekday - 1));
        startDate = DateTime(startDate.year, startDate.month, startDate.day);
      } else if (period == 'This Month') {
        startDate = DateTime(now.year, now.month, 1);
      } else {
        // Fallback or no specific period filter
        startDate = DateTime(2000); // A very old date if no specific period is chosen
      }
      dateFrom = startDate;
      dateTo = endDate;
    }

    // Add date range parameters if provided
    if (dateFrom != null) {
      // Format date to 'YYYY-MM-DD' as typically expected by APIs
      queryParams['date_from'] = DateFormat('yyyy-MM-dd').format(dateFrom);
    }
    if (dateTo != null) {
      queryParams['date_to'] = DateFormat('yyyy-MM-dd').format(dateTo);
    }

    if (serviceType != null && _serviceTypeToIdMap.containsKey(serviceType)) {
      queryParams['service_type_id'] = _serviceTypeToIdMap[serviceType];
    }

    // Get the client token
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/history?page=1&date_from=2025-07-15&date_to=2025-07-22&service_type_id=1',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token', // Add the Authorization header
          },
        ),
      );

      if (response.statusCode == 200) {

        final Map<String, dynamic> responseBody = response.data;

        if (responseBody.containsKey('data') && responseBody['data'].containsKey('subscriptions')) {
          final List<dynamic> subscriptionsData = responseBody['data']['subscriptions'];
          return subscriptionsData.map((json) => subscriptionHistorie.fromJson(json)).toList();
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