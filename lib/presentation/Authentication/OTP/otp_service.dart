// otp_service.dart

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../../app/constants.dart';
import '../../resources/routes_manager.dart';
import '../Login/auth_service-login.dart';
import '../newPassword/reset_password_screen.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences

class OTPLogic {
  final BuildContext context;
  final List<TextEditingController> otpControllers;
  final List<FocusNode> otpFocusNodes;
  final String phone;
  final String? fcmToken;
  final AuthService _authService;

  OTPLogic({
    required this.context,
    required this.otpControllers,
    required this.otpFocusNodes,
    required this.phone,
    this.fcmToken,
    required AuthService authService,
  }) : _authService = authService;

  void onOTPChanged(String value, int index) {
    if (value.length == 1) {
      if (index < otpControllers.length - 1) {
        otpFocusNodes[index + 1].requestFocus();
      } else {
        otpFocusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
  }
  static const String _tokenKey = 'client_token'; // Key for the client token

  // Helper method to retrieve the token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
/////////////////////////////////////////////////////////////////////////////////////////

  Future<void> onResetPasswordPressed() async {

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    String fullOtp = otpControllers.map((c) => c.text).join();

    if (fullOtp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the complete 6-digit OTP')),
      );
      return;
    }

    final int? otpAsInt = int.tryParse(fullOtp);

    if (otpAsInt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP format. Please enter digits only.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verifying OTP: $fullOtp...')));

    try {
      // Modified Dio instance with specified headers
      final Dio dio = Dio(BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'en', // Added Accept-Language header

        },
      ));
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: false,
        ),
      );

      final String? clientToken = await _authService.getToken();

      if (clientToken == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication token not found. Please log in again.')),
        );
        return;
      }

      final Map<String, dynamic> data = {
        'otp': otpAsInt,
        'phone': phone,
      };
      if (fcmToken != null) {
        data['FCM_token'] = fcmToken!;
      }

      final response = await dio.post(
        '${Constants.baseUrl1}/client/auth/forgot-password/validate-otp',
        options: Options(
          headers: <String, String>{
            // Authorization header is added here, specific to this request
            'Authorization': 'Bearer $clientToken',
          },
        ),
        data: data,
      );

      if (response.statusCode == 200) {
        final String message = response.data['message'] ?? 'OTP verified successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Success: ${response.statusCode} - $message')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const ResetPasswordScreen()),
        );
      } else {
        final String errorMessage = response.data['message'] ?? 'OTP verification failed.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${response.statusCode} - ${response.statusMessage ?? errorMessage}',
            ),
          ),
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'An error occurred';
      if (e.response != null) {
        if (e.response!.data is Map<String, dynamic> && e.response!.data.containsKey('message')) {
          errorMessage = e.response!.data['message'];
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        } else {
          errorMessage = 'Server error: ${e.response?.statusCode}';
        }
      } else {
        errorMessage = 'Network error: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected Error: ${e.toString()}')),
      );
    }
  }

///////////////////////////////////////////////////////////////////////////////////

  Future<void> onResendOTPTapped() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Resending OTP...')));

    try {
      // Configure Dio instance with headers similar to _dio in auth_service-login.dart
      final Dio dio = Dio(BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ));
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: false,
        ),
      );

      final Map<String, String> data = {
        'phone': phone,
      };
      if (fcmToken != null) {
        data['FCM_token'] = fcmToken!;
      }

      final response = await dio.post(
        '${Constants.baseUrl1}/client/auth/resendOtp',
        options: Options(
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
        ),
        data: data,
      );

      if (response.statusCode == 200) {
        final String message = response.data['message'] ?? 'OTP resent successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Success: ${response.statusCode} - $message')),
        );
        for (var controller in otpControllers) {
          controller.clear();
        }
        otpFocusNodes[0].requestFocus();
      } else {
        final String errorMessage = response.data['message'] ?? 'Failed to resend OTP.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${response.statusCode} - ${response.statusMessage ?? errorMessage}',
            ),
          ),
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'An error occurred';
      if (e.response != null) {
        if (e.response!.data is Map<String, dynamic> && e.response!.data.containsKey('message')) {
          errorMessage = e.response!.data['message'];
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        } else {
          errorMessage = 'Server error: ${e.response?.statusCode}';
        }
      } else {
        errorMessage = 'Network error: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected Error: ${e.toString()}')),
      );
    }
  }

/////////////////////////////////////////////////////////////////////////////////////////////////////////

  Future<void> onRegistrationOtpPressed() async {
    String fullOtp = otpControllers.map((c) => c.text).join();

    if (fullOtp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the complete 6-digit OTP')),
      );
      return;
    }

    final int? otpAsInt = int.tryParse(fullOtp);

    if (otpAsInt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP format. Please enter digits only.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verifying OTP: $fullOtp...')));
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      // FIX: Configure Dio instance to follow redirects
      final Dio dio = Dio(BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
      ));
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: false,
        ),
      );

      final Map<String, dynamic> data = {
        'otp': otpAsInt,
        'phone': phone,
      };
      if (fcmToken != null) {
        data['FCM_token'] = fcmToken!;
      }

      final response = await dio.post(
        '${Constants.baseUrl1}/client/auth/register/validate-otp',
        options: Options(
          headers: {
        'Authorization': 'Bearer $token',

          },
        ),
        data: data,
      );

      if (response.statusCode == 200) {
        final String message = response.data['message'] ?? 'OTP verified successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Success: ${response.statusCode} - $message')),
        );
        Navigator.pushReplacementNamed(context, Routes.WelcomeRoute);
      } else {
        final String errorMessage = response.data['message'] ?? 'OTP verification failed.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${response.statusCode} - ${response.statusMessage ?? errorMessage}',
            ),
          ),
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'An error occurred';
      if (e.response != null) {
        if (e.response!.data is Map<String, dynamic> && e.response!.data.containsKey('message')) {
          errorMessage = e.response!.data['message'];
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        } else {
          errorMessage = 'Server error: ${e.response?.statusCode}';
        }
      } else {
        errorMessage = 'Network error: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected Error: ${e.toString()}')),
      );
    }
  }
}