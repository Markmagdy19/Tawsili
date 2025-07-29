import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import '../../../../app/constants.dart';
import 'models.dart';

class ApiServiceDetails {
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

  Future<Subscription> fetchSubscriptionDetails(String id) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }


    try {
      final response = await _dio.get('${Constants.baseUrl1}/client/subscriptions/car/$id',
          options: Options(
        headers: {
        'Authorization': 'Bearer $token', // Add the Authorization header
        },
          ),);


      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = response.data;
        final apiResponse = ApiResponse.fromJson(jsonResponse);

        debugPrint('API Response Status: ${apiResponse.status}');
        debugPrint('API Response Message: ${apiResponse.message}');

        if (apiResponse.status) {
          return apiResponse.data.subscription;
        } else {
          throw Exception('API Error: ${apiResponse.message}');
        }
      } else {
        throw Exception('Failed to load subscription details: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        debugPrint('Dio Error: ${e.response?.statusCode} - ${e.response?.data}');
        throw Exception('Failed to fetch subscription details: ${e.response?.statusCode}');
      } else {
        debugPrint('Dio Error (connection/request setup): ${e.message}');
        throw Exception('Failed to connect to API: ${e.message}');
      }
    } catch (e) {
      debugPrint('An unexpected error occurred: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }
}