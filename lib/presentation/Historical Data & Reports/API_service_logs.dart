import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../app/constants.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import


class RideLog {
  final String planId;
  final String date;
  final String time; // This is essentially pickUpTime
  final String pickupLocation;
  final String status;
  final bool isCompleted;
  final String? dropOffLocation; // Added for RideDetailsScreen
  final String? pickUpTime;      // Added for RideDetailsScreen
  final String? dropOffTime;     // Added for RideDetailsScreen
  final String? driverName;      // Added for RideDetailsScreen
  final String? driverPictureUrl; // Added for RideDetailsScreen
  final String? carPlate;        // Added for RideDetailsScreen
  final String? carDetails;      // Added for RideDetailsScreen
  final String? driverNotes;     // Added for RideDetailsScreen
  final String? complaints;      // Added for RideDetailsScreen

  RideLog({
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
  });

  factory RideLog.fromJson(Map<String, dynamic> json) {
    // Parse date and time from 'ride_date'
    DateTime rideDateTime = DateTime.parse(json['ride_date']);
    String formattedDate = DateFormat('MMMM d, yyyy').format(rideDateTime); // e.g., June 11, 2025
    String formattedTime = DateFormat('h:mm a').format(rideDateTime); // e.g., 8:30 AM

    String pickupLoc = json['pick_up']['address'] ?? 'N/A'; // Accessing 'address' under 'pick_up'
    String? dropOffLoc = json['drop_off']?['address']; // Accessing 'address' under 'drop_off'

    String logStatus = json['status'] ?? 'Pending'; // Get status directly from 'status' field
    bool logIsCompleted = (logStatus.toLowerCase() == 'completed' || logStatus.toLowerCase() == 'finished');

    // Extract Driver Details
    String? driverName = json['driver']?['name'] as String?; // Accessing 'name' under 'driver'
    String? driverPictureUrl = json['driver']?['profile_picture'] as String?; // Accessing 'profile_picture' under 'driver'

    // Extract Car Details
    String? carPlate = json['car']?['car_plate_number'] as String?; // Accessing 'car_plate_number' under 'car'
    String? make = json['car']?['car_make'] as String?; // Accessing 'car_make' under 'car'
    String? model = json['car']?['car_model'] as String?; // Accessing 'car_model' under 'car'
    String? color = json['car']?['car_color'] as String?; // Accessing 'car_color' under 'car'
    String? carDetails = [color, make, model].whereType<String>().join(' ');
    if (carDetails.trim().isEmpty) carDetails = null;

    // Extract other optional fields
    String? driverNotes = json['driver_notes'] as String?;
    String? complaints = json['complaint_id'] != null ? 'Complaint ID: ${json['complaint_id']}' : null; // Assuming complaints could be linked to an ID

    // Drop-off time could be a separate field in JSON
    String? apiDropOffTime = json['drop_off_time'] != null
        ? DateFormat('h:mm a').format(DateTime.parse(json['drop_off_time']))
        : null;


    return RideLog(
      planId: 'P.C. Plan # ID ${json['subscription_code'] ?? 'N/A'}', // Use 'subscription_code' for planId
      date: formattedDate,
      time: formattedTime, // This is pickup time
      pickupLocation: pickupLoc,
      status: logStatus,
      isCompleted: logIsCompleted,
      dropOffLocation: dropOffLoc,
      pickUpTime: formattedTime, // Using the same formattedTime as 'time'
      dropOffTime: apiDropOffTime,
      driverName: driverName,
      driverPictureUrl: driverPictureUrl,
      carPlate: carPlate,
      carDetails: carDetails,
      driverNotes: driverNotes,
      complaints: complaints,
    );
  }
}

class RideLogsApi {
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

  // A simple mapping from service type string to ID (YOU NEED TO VERIFY THESE IDs WITH YOUR BACKEND)
  final Map<String, int> _serviceTypeToIdMap = {
    'Private Car': 1, // Example ID
    'University Bus': 2, // Example ID
    'School Bus': 3, // Example ID
    // Add other service types as needed
  };


  Future<List<RideLog>> getRideLogs({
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
        '${Constants.baseUrl1}/client/subscriptions/rides/history?page=1',
        queryParameters: queryParams, // Pass parameters here
        options: Options(
          headers: {
            'Authorization': 'Bearer $token', // Add the Authorization header
          },
        ),

      );


      if (response.statusCode == 200) {

        final Map<String, dynamic> responseBody = response.data;

        // **FIX:** Change 'subscriptions' to 'rides' as per your JSON structure
        if (responseBody.containsKey('data') && responseBody['data'].containsKey('rides')) {
          final List<dynamic> ridesData = responseBody['data']['rides']; // Access 'rides' key
          return ridesData.map((json) => RideLog.fromJson(json)).toList();
        } else {
          throw Exception('API response structure is unexpected: Missing "data" or "rides" key.'); // Updated error message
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








  Future<RideLog> getRideDetails(String rideId) async {



    Future<String?> getToken() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    }


    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/ride/$rideId?service_type=car',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = response.data;
        if (responseBody.containsKey('data')) {
          return RideLog.fromJson(responseBody['data']);
        } else {
          throw Exception('API response structure is unexpected: Missing "data" key.');
        }
      } else {
        throw Exception('Failed to load ride details: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('Dio error: ${e.response?.statusCode} - ${e.response?.statusMessage}');
        throw Exception('Server error: ${e.response?.statusMessage}');
      } else {
        print('Dio error: ${e.message}');
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }















}