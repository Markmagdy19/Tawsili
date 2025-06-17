import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../app/constants.dart';
import '../../resources/routes_manager.dart';
import '../newPassword/reset_password_screen.dart';

class OTPLogic {
  final BuildContext context;
  final List<TextEditingController> otpControllers;
  final List<FocusNode> otpFocusNodes;
  final String phoneNumber; // Added this line

  OTPLogic({
    required this.context,
    required this.otpControllers,
    required this.otpFocusNodes,
    required this.phoneNumber, // Added this line
  });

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

  Future<void> onResetPasswordPressed() async {
    String fullOtp = otpControllers.map((c) => c.text).join();

    if (fullOtp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the complete 6-digit OTP')),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Verifying OTP: $fullOtp...')));

    try {
      final Dio dio = Dio(); // Create a Dio instance

      final response = await dio.post(
        '${Constants.baseUrl}/v1/auth/client/forget_password',
        options: Options(
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
        ),
        data: <String, String>{'otp': fullOtp, 'phoneNumber': phoneNumber}, // Modified this line
      );

      if (response.statusCode == 200) {
        final String message =
            response.data['message'] ?? 'OTP verified successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Success: ${response.statusCode} - $message')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const ResetPasswordScreen()),
        );
      } else {
        final String errorMessage =
            response.data['message'] ?? 'OTP verification failed.';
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
        errorMessage =
            e.response?.data['message'] ??
                'Server error: ${e.response?.statusCode}';
      } else {
        errorMessage = 'Network error: ${e.message}';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected Error: ${e.toString()}')),
      );
    }
  }

  Future<void> onResendOTPTapped() async {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Resending OTP...')));

    try {
      final Dio dio = Dio(); // Create a Dio instance

      final response = await dio.post(
        '${Constants.baseUrl}/v1/auth/client/resend_otp',
        options: Options(
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
        ),
        data: <String, String>{'phoneNumber': phoneNumber}, // Modified this line
      );

      if (response.statusCode == 200) {
        final String message =
            response.data['message'] ?? 'OTP resent successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Success: ${response.statusCode} - $message')),
        );
        for (var controller in otpControllers) {
          controller.clear();
        }
        otpFocusNodes[0].requestFocus();
      } else {
        final String errorMessage =
            response.data['message'] ?? 'Failed to resend OTP.';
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
        errorMessage =
            e.response?.data['message'] ??
                'Server error: ${e.response?.statusCode}';
      } else {
        errorMessage = 'Network error: ${e.message}';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected Error: ${e.toString()}')),
      );
    }
  }

  Future<void> onRegistrationOtpPressed() async {
    String fullOtp = otpControllers.map((c) => c.text).join();

    if (fullOtp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the complete 6-digit OTP')),
      );

      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Verifying OTP: $fullOtp...')));

    try {
      final Dio dio = Dio(); // Create a Dio instance

      final response = await dio.post(
        '${Constants.baseUrl}/v1/auth/client/register_otp',
        options: Options(
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
        ),
        data: <String, String>{'otp': fullOtp, 'phoneNumber': phoneNumber}, // Modified this line
      );

      if (response.statusCode == 200) {
        final String message =
            response.data['message'] ?? 'OTP verified successfully!';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Success: ${response.statusCode} - $message')),
        );

        Navigator.pushReplacementNamed(context, Routes.WelcomeRoute);

      } else {
        final String errorMessage =
            response.data['message'] ?? 'OTP verification failed.';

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
        errorMessage =
            e.response?.data['message'] ??
                'Server error: ${e.response?.statusCode}';
      } else {
        errorMessage = 'Network error: ${e.message}';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected Error: ${e.toString()}')),
      );
    }
  }
}