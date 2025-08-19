// API_service.dart

import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app/constants.dart';
import '../../university_bus/active_university_bus_subscription/models.dart';
import '../Subscription_private_car_package/models.dart';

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

  // Changed the return type from Future<void> to Future<Map<String, dynamic>> to match the calling function
  Future<Map<String, dynamic>> applyVoucher(BuildContext context, String voucherCode) async {
    const String apiUrl = '${Constants.baseUrl1}/client/vouchers/apply';

    final prefs = await SharedPreferences.getInstance();
    final clientToken = prefs.getString('client_token');

    if (clientToken == null || clientToken.isEmpty) {
      throw Exception('Client token not found. Please log in again.');
    }

    try {
      Response response = await _dio.post(
        apiUrl,
        data: {
          'code': voucherCode,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $clientToken',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        final Map<String, dynamic> responseData = response.data['data'];
        return {
          'amount': responseData['amount'],
          'type': responseData['type'],
        };
      } else {
        throw Exception(response.data['message'] ?? 'Failed to apply voucher.');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        // Handle Dio-specific errors, extracting a message if available
        throw Exception(e.response?.data['message'] ?? 'Something went wrong on the server.');
      } else {
        // Handle network errors
        throw Exception('Network Error: Could not connect to the server.');
      }
    } catch (e) {
      // Handle any other unexpected errors
      throw Exception('An unexpected error occurred: $e');
    }
  }


  Future<String> subscribeToService(
      BuildContext context,
      double totalAmount,
      String paymentMethod,
      int packageId,
      List<Map<String, dynamic>> addresses,
      List<String> schedule,
      double discount,
      ) async {
    const String apiUrl = '${Constants.baseUrl1}/client/subscriptions/car/submit';

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Subscribing...')),
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final clientToken = prefs.getString('client_token');

      if (clientToken == null || clientToken.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Client token not found. Please log in again.')),
        );
        throw Exception('Client token not found.');
      }

      Response response = await _dio.post(
        apiUrl,
        data: {
          'package_id': packageId,
          'schedule': schedule,
          'addresses': addresses,
          // Removed payment_method and discount as they are commented out in the original file,
          // but if they are meant to be used, they should be uncommented here.
          // 'payment_method': paymentMethod,
          // 'discount': discount,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $clientToken',
          },
        ),
      );

      if (response.statusCode == 201 && response.data['status'] == true) {
        // Assuming the response returns the subscription ID in a field like 'id'
        // or a similar identifier. This part might need adjustment based on the actual API response.
        return response.data['data']['id'].toString();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create subscription.');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        String errorMessage = e.response?.data['message'] ?? 'Failed to process your request.';
        throw Exception('API Error: $errorMessage');
      } else {
        throw Exception('Network Error: Could not connect to the server.');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }


  Future<Subscription>getSubscriptionDetails(String subscriptionId, ) async {
    final String apiUrl = '${Constants.baseUrl1}/client/subscriptions/car/$subscriptionId';

    try {
      final prefs = await SharedPreferences.getInstance();
      final clientToken = prefs.getString('client_token');

      if (clientToken == null || clientToken.isEmpty) {
        throw Exception('Client token not found. Please log in again.');
      }

      final response = await _dio.get(
        apiUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $clientToken',
            'Accept-Language': 'en',

          },
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        return Subscription.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to load subscription details: ${response.data['message']}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to load subscription details: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<UniSubscription>getUniSubscriptionDetails(String subscriptionId, ) async {

    final String apiUrl = '${Constants.baseUrl1}/client/subscriptions/university/$subscriptionId';

    try {
      final prefs = await SharedPreferences.getInstance();
      final clientToken = prefs.getString('client_token');

      if (clientToken == null || clientToken.isEmpty) {
        throw Exception('Client token not found. Please log in again.');
      }

      final response = await _dio.get(
        apiUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $clientToken',
            'Accept-Language': 'en',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        return UniSubscription.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to load subscription details: ${response.data['message']}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to load subscription details: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<Subscription> fetchUniSubscriptionDetails(String id) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }


    try {
      final response = await _dio.get('${Constants.baseUrl1}/client/subscriptions/university/$id',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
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