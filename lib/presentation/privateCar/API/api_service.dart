import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../../app/constants.dart';
import '../Subscription_private_car_package/models.dart';




final Dio _dio = Dio(
  BaseOptions(
    baseUrl: Constants.baseUrl1,
  ),
);

void setupDio() {
  _dio.interceptors.add(PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: false,
    maxWidth: 90,
  ));
}


void initializeApiService() {
  setupDio();
}

Future<void> applyVoucher(BuildContext context, String voucherCode, Function(double amount, String type) onVoucherApplied) async {
  if (voucherCode.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a voucher code.')),
    );
    return;
  }

  const String apiUrl = '${Constants.baseUrl1}/client/vouchers/apply';

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Applying voucher...')),
  );

  try {
    final prefs = await SharedPreferences.getInstance();
    final clientToken = prefs.getString('client_token');

    if (clientToken == null || clientToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client token not found. Please log in again.')),
      );
      return;
    }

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

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = response.data;

      if (responseData['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Success: ${responseData['message'] ?? 'Voucher applied successfully!'}'),
            backgroundColor: Colors.green,
          ),
        );
        print('Voucher applied successfully!');
        print('Amount: ${responseData['data']['amount']}, Type: ${responseData['data']['type']}');

        if (responseData['data'] != null && responseData['data']['amount'] != null && responseData['data']['type'] != null) {
          onVoucherApplied(responseData['data']['amount'], responseData['data']['type']);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${responseData['message'] ?? 'Failed to apply voucher.'}'),
            backgroundColor: Colors.orange,
          ),
        );
        print('Failed to apply voucher: ${responseData['message']}');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${response.statusMessage ?? 'Server responded with an error.'} (Status: ${response.statusCode})'),
          backgroundColor: Colors.red,
        ),
      );
      print('API Error: Status ${response.statusCode}, Message: ${response.statusMessage}');
      print('Response Data: ${response.data}');
    }
  } on DioException catch (e) {
    if (e.response != null) {
      print('DioError: Status ${e.response?.statusCode}, Data: ${e.response?.data}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('API Error: ${e.response?.data['message'] ?? 'Something went wrong on the server.'}'),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      print('DioError: Request failed: ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network Error: ${e.message ?? 'Could not connect to the server.'}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (e) {
    print('Unexpected Error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('An unexpected error occurred: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

Future<void> subscribeToService(
    BuildContext context,
    double totalAmount,
    String paymentMethod,
    int packageId,
    List<Map<String, dynamic>> addresses,
    List<String> schedule,
    double discount,
    ) async {
  const String apiUrl = '/client/subscriptions/car/submit';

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
      return;
    }

    Response response = await _dio.post(
      apiUrl,
      data: {
        'package_id': packageId,
        'schedule': schedule,
        'addresses': addresses,
        'payment_method': paymentMethod,
        'discount': discount,
      },
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $clientToken',
        },
      ),
    );

    print('API Call Status Code: ${response.statusCode}');
    print('API Call Response Data: ${response.data}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = response.data;
      if (responseData['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Success: ${responseData['message'] ??
                'Subscription created successfully!'}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${responseData['message'] ??
                'Failed to create subscription.'}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${response.statusMessage ??
              'Server responded with an error.'} (Status: ${response
              .statusCode})'),
          backgroundColor: Colors.red,
        ),
      );
      print('API Error: Status ${response.statusCode}, Message: ${response
          .statusMessage}');
      print('Response Data: ${response.data}');
    }
  } on DioException catch (e) {
    if (e.response != null) {
      print('DioError: Status ${e.response?.statusCode}, Data: ${e.response
          ?.data}');
      String errorMessage = 'An unknown error occurred on the server.';

      // Check if the response data is a valid JSON Map
      if (e.response?.data is Map<String, dynamic>) {
        errorMessage =
            e.response?.data['message'] ?? 'Failed to process your request.';
      } else if (e.response?.statusCode == 302) {
        errorMessage = 'Authentication failed. Please log in again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('API Error: $errorMessage'),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      print('DioError: Request failed: ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network Error: ${e.message ??
              'Could not connect to the server.'}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}




