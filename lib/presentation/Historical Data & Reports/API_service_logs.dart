import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../app/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../resources/language/language_notifier.dart';

// The provider for the API service instance
final rideLogsApiProvider = Provider<RideLogsApi>((ref) {
  // Pass the ref to the API class to allow it to read other providers
  return RideLogsApi(ref);
});

class RideLog {
  final String planId;
  final String date;
  final String time;
  final String rawDate;
  final String serviceType;
  final String? routeName;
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

  RideLog({
    this.routeName,
    required this.serviceType,
    required this.planId,
    required this.date,
    required this.time,
    required this.rawDate,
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
    DateTime rideDateTime = DateTime.parse(json['ride_date']);
    String formattedDate = DateFormat('MMMM d, yyyy').format(rideDateTime);
    String formattedTime = DateFormat('h:mm a').format(rideDateTime);

    String pickupLoc = json['pick_up']['address'] ?? 'N/A';
    String? dropOffLoc = json['drop_off']?['address'];

    String logStatus = json['status'] ?? 'Pending';
    bool logIsCompleted = (logStatus.toLowerCase() == 'completed' || logStatus.toLowerCase() == 'finished');

    String? driverName = json['driver']?['name'] as String?;
    String? driverPictureUrl = json['driver']?['profile_picture'] as String?;

    String? carPlate = json['car']?['car_plate_number'] as String?;
    String? make = json['car']?['car_make'] as String?;
    String? model = json['car']?['car_model'] as String?;
    String? color = json['car']?['car_color'] as String?;
    String? carDetails = [color, make, model].whereType<String>().join(' ');
    if (carDetails.trim().isEmpty) carDetails = null;

    String? driverNotes = json['driver_notes'] as String?;
    String? complaints = json['complaint_id'] != null ? 'Complaint ID: ${json['complaint_id']}' : null;

    String? apiDropOffTime;
    if (json['drop_off_time'] != null && (json['drop_off_time'] as String).isNotEmpty) {
      apiDropOffTime = DateFormat('h:mm a').format(DateTime.parse(json['drop_off_time']));
    } else {
      apiDropOffTime = null;
    }

    return RideLog(
      routeName: json['route_name'] ?? 'N/A',
      planId: '${json['subscription_code'] ?? 'N/A'}',
      date: formattedDate,
      time: formattedTime,
      rawDate: json['ride_date'],
      pickupLocation: pickupLoc,
      serviceType: json['service_type'] ?? 'N/A',
      status: logStatus,
      isCompleted: logIsCompleted,
      dropOffLocation: dropOffLoc,
      pickUpTime: formattedTime,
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

// This class handles the API calls and is no longer a widget.
class RideLogsApi {
  final Ref _ref;
  late final Dio _dio;
  static const String _tokenKey = 'client_token';

  final Map<String, int> _serviceTypeToIdMap = {
    'Private Car': 1,
    'University Bus': 2,
    'School Bus': 3,
  };

  // Constructor now takes a Ref to read providers
  RideLogsApi(this._ref) {
    _dio = Dio(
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
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<List<RideLog>> getRideLogs({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? serviceType,
    String? period,
  }) async {
    Map<String, dynamic> queryParams = {};

    if (period != null) {
      DateTime now = DateTime.now();
      DateTime startDate;
      DateTime endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);

      if (period == 'Today') {
        startDate = DateTime(now.year, now.month, now.day);
      } else if (period == 'This Week') {
        startDate = now.subtract(Duration(days: now.weekday - 1));
        startDate = DateTime(startDate.year, startDate.month, startDate.day);
      } else if (period == 'This Month') {
        startDate = DateTime(now.year, now.month, 1);
      } else {
        startDate = DateTime(2000);
      }
      dateFrom = startDate;
      dateTo = endDate;
    }

    if (dateFrom != null) {
      queryParams['date_from'] = DateFormat('yyyy-MM-dd').format(dateFrom);
    }
    if (dateTo != null) {
      queryParams['date_to'] = DateFormat('yyyy-MM-dd').format(dateTo);
    }

    if (serviceType != null && _serviceTypeToIdMap.containsKey(serviceType)) {
      queryParams['service_type_id'] = _serviceTypeToIdMap[serviceType];
    }

    queryParams['page'] = 1;

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      // Get the current locale from the provider using the injected Ref
      final locale = _ref.read(localeProvider);
      final languageCode = locale.languageCode;

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/rides/history',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode,
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = response.data;
        if (responseBody.containsKey('data') && responseBody['data'].containsKey('rides')) {
          final List<dynamic> ridesData = responseBody['data']['rides'];
          return ridesData.map((json) => RideLog.fromJson(json)).toList();
        } else {
          throw Exception('API response structure is unexpected: Missing "data" or "rides" key.');
        }
      } else {
        throw Exception('Failed to load ride logs: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception('Server error: ${e.response?.statusMessage}');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<RideLog> getRideDetails(String rideId) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final locale = _ref.read(localeProvider);
      final languageCode = locale.languageCode;

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/ride/$rideId?service_type=car',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode,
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
        throw Exception('Server error: ${e.response?.statusMessage}');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }
}