import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../app/constants.dart';




final Dio _dio = Dio();


Future<void> applyVoucher(BuildContext context, String voucherCode) async {
  if (voucherCode.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a voucher code.')),
    );
    return;
  }


  const String apiUrl = '${Constants.baseUrl}/v1/subscription/client/private_car/apply_voucher';


  // You might want to show a loading indicator here (e.g., a CircularProgressIndicator)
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
        // Here you would typically update your UI to show the new total/discount
        // For example, using a State management solution (Provider, BLoC, Riverpod, setState etc.)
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