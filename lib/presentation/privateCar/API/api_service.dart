import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../app/constants.dart';




final Dio _dio = Dio();


Future<void> applyVoucher(BuildContext context, String voucherCode, Function(double amount, String type) onVoucherApplied) async {
  if (voucherCode.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a voucher code.')),
    );
    return;
  }


  const String apiUrl = '${Constants.baseUrl}/v1/subscription/client/private_car/apply_voucher';


  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Applying voucher...')),
  );

  try {
    // Making a POST request with Dio
    Response response = await _dio.post(
      apiUrl,
      data: {
        'voucher_code': voucherCode, // Key should match what your API expects
      },
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          // Add any other headers your API might require, e.g., for authentication
          // 'Authorization': 'Bearer your_auth_token_here',
        },
      ),
    );

    // Check the response status code
    if (response.statusCode == 200) {
      // API call was successful
      final Map<String, dynamic> responseData = response.data; // Dio automatically parses JSON for you

      if (responseData['status'] == true) {
        // Voucher applied successfully
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Success: ${responseData['message'] ?? 'Voucher applied successfully!'}'),
            backgroundColor: Colors.green,
          ),
        );
        print('Voucher applied successfully!');
        print('Amount: ${responseData['data']['amount']}, Type: ${responseData['data']['type']}');

        // Call the callback to update the UI
        if (responseData['data'] != null && responseData['data']['amount'] != null && responseData['data']['type'] != null) {
          onVoucherApplied(responseData['data']['amount'], responseData['data']['type']);
        }
      } else {
        // API returned success status (200), but application failed
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${responseData['message'] ?? 'Failed to apply voucher.'}'),
            backgroundColor: Colors.orange,
          ),
        );
        print('Failed to apply voucher: ${responseData['message']}');
      }
    } else {
      // API returned an error status code (e.g., 400, 401, 500)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${response.statusMessage ?? 'Server responded with an error.'} (Status: ${response.statusCode})'),
          backgroundColor: Colors.red,
        ),
      );
      print('API Error: Status ${response.statusCode}, Message: ${response.statusMessage}');
      print('Response Data: ${response.data}');
    }
  } on DioException catch (e) { // Catch Dio-specific errors
    if (e.response != null) {
      // The server responded with a status code other than 2xx
      print('DioError: Status ${e.response?.statusCode}, Data: ${e.response?.data}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('API Error: ${e.response?.data['message'] ?? 'Something went wrong on the server.'}'),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      // Something happened in setting up or sending the request that triggered an Error
      print('DioError: Request failed: ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network Error: ${e.message ?? 'Could not connect to the server.'}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (e) {
    // Catch any other unexpected errors
    print('Unexpected Error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('An unexpected error occurred: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

// New function for the Subscribe API call
Future<void> subscribeToService(BuildContext context, double totalAmount, String paymentMethod) async {
  const String apiUrl = '${Constants.baseUrl}/v1/subscription/client/private_car';

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Subscribing...')),
  );

  try {
    Response response = await _dio.post(
      apiUrl,
      data: {
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        // Add other required parameters based on your API's expectations.
        // For example, if you need user ID, address IDs, weekdays, time slots, etc.
        // For now, I'm using the example data provided in the JSON, you'll need to
        // replace these with actual values from your app's state or user input.
        'addresses': [
          {
            "id": 1,
            "title": "Home",
            "address": "Fifth settlement",
            "lng": 10.0000,
            "lat": 12.012312
          },
          {
            "id": 2,
            "title": "Work",
            "address": "Sheraton",
            "lng": 10.0000,
            "lat": 12.012312
          }
        ],
        'weekdays': [
          "sunday",
          "monday",
          "tuesday",
          "wednesday",
          "thursday"
        ],
        'time': [
          {
            "address_id": 1,
            "time": "2025-06-01 09:00:00"
          },
          {
            "address_id": 2,
            "time": "2025-06-01 16:00:00"
          }
        ],
        'subscription_fees': 500.0, // This should likely come from state or be calculated
        'discount': 100.0,         // This should come from state (_voucherDiscountAmount)
      },
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          // Add any other headers your API might require, e.g., for authentication
          // 'Authorization': 'Bearer your_auth_token_here',
        },
      ),
    );

    print('API Call Status Code: ${response.statusCode}'); // Print status code
    print('API Call Response Data: ${response.data}');     // Print full response

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = response.data;
      if (responseData['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Success: ${responseData['message'] ?? 'Subscription created successfully!'}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${responseData['message'] ?? 'Failed to create subscription.'}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${response.statusMessage ?? 'Server responded with an error.'} (Status: ${response.statusCode})'),
          backgroundColor: Colors.red,
        ),
      );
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