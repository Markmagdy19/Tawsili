import 'package:dio/dio.dart';
import 'package:flutter/material.dart'; // <-- Add this import for the 'Locale' type
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/constants.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../resources/language/language_notifier.dart';


final subscriptionApiProvider = Provider<SubscriptionApi>((ref) {
  // Watch the locale provider. When it changes, this provider will be re-created.
  final locale = ref.watch(localeProvider);
  // Pass the current locale into the SubscriptionApi constructor.
  return SubscriptionApi(ref, locale);
});



class subscriptionHistorie {
  final String planId;
  final String serviceType;
  final String cancelledAt;
  final String status;
  final String date;
  final String time;
  final String pickupLocation;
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
  final String? renewalDate;
  final List<String>? selectedDays;
  final double? paidAmount;

  subscriptionHistorie({
    required this.cancelledAt,
    required this.serviceType,
    required this.planId,
    required this.date,
    required this.time,
    required this.pickupLocation,
    this.dropOffLocation,
    this.pickUpTime,
    this.dropOffTime,
    this.driverName,
    this.driverPictureUrl,
    this.carPlate,
    this.carDetails,
    this.driverNotes,
    this.complaints,
    this.renewalDate,
    this.selectedDays,
    this.paidAmount,
    required this.status,
    this.isCompleted = false,
  });

  factory subscriptionHistorie.fromJson(Map<String, dynamic> json) {
    String serviceType = json['service_type'];
    String pickupLocation;
    String time;
    String? dropOffLocation;
    String? pickUpTime;
    String? dropOffTime;
    List<String>? selectedDays;

    if (serviceType == 'university') {
      pickupLocation = json['departure_route']['points'][0]['address'];
      time = json['departure_route']['schedule'].values.first;
      dropOffLocation = json['return_route']?['points']?[0]['address'];
      pickUpTime = json['departure_route']?['schedule']?.values.first;
      dropOffTime = json['return_route']?['schedule']?.values.first;
      selectedDays = (json['departure_route']?['schedule'] as Map?)?.keys.toList().cast<String>();
    }
    else {
      pickupLocation = json['addresses'][0]['address'];
      time = json['time'][0]['time'];
      dropOffLocation = json['addresses']?[1]['address'];
      pickUpTime = json['time']?[0]['time'];
      dropOffTime = json['time']?[1]['time'];
      selectedDays = (json['weekdays'] as List?)?.cast<String>();
    }

    return subscriptionHistorie(
      cancelledAt: json['cancelled_at'] as String,
      planId: json['code'] as String,
      serviceType: serviceType,
      status: json['status'] as String,
      date: json['subscription_date'] as String,
      time: time,
      pickupLocation: pickupLocation,
      isCompleted: false,
      dropOffLocation: dropOffLocation,
      pickUpTime: pickUpTime,
      dropOffTime: dropOffTime,
      renewalDate: json['subscription_renewal_date'] as String?,
      selectedDays: selectedDays,
      paidAmount: (json['total'] as num?)?.toDouble(),

      driverName: null,
      driverPictureUrl: null,
      carPlate: null,
      carDetails: null,
      driverNotes: null,
      complaints: null,
    );
  }
}


class SubscriptionApi {
  final Ref _ref;
  final Locale _locale; // <-- Add this field to store the locale
  late final Dio _dio;
  static const String _tokenKey = 'client_token';

  // Modify the constructor to accept the Locale
  SubscriptionApi(this._ref, this._locale) {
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

  Future<List<subscriptionHistorie>> getSubscriptionLogs({
    DateTime? dateFrom,
    DateTime? dateTo,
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

    queryParams['page'] = 1;

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {

      // final locale = _ref.read(localeProvider); // <-- REMOVE THIS LINE
      final languageCode = _locale.languageCode;   // <-- USE THE STORED LOCALE

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/subscriptions/history',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept-Language': languageCode, // <-- This will now be correct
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
        throw Exception('Failed to load subscriptions: ${response.statusCode}');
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