import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../app/constants.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../../resources/strings_manager.dart';
import '../../resources/values_manager.dart';
import 'Auth_service.dart';


class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({super.key});

  @override
  State<ForgetPasswordPage> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  final TextEditingController _PhoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthServiceForget _authService = AuthServiceForget();

  bool _isLoading = false;

  @override
  void dispose() {
    _PhoneController.dispose();
    super.dispose();
  }

  Future<void> _onContinuePressed() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Show loading indicator
      });

      final String phoneNumber = _PhoneController.text.trim();
      // The apiUrl variable here is not used in AuthServiceForget and can be removed if not needed elsewhere.
      // const String apiUrl ='${Constants.baseUrl}/v1/auth/client/forget_password';

      // Define your 12 headers here. Replace placeholder values with actual ones.
      final Map<String, dynamic> customHeaders = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        'Authorization': 'Bearer YOUR_AUTH_TOKEN', // IMPORTANT: Replace with your actual token
        'Custom-Header-1': 'Value1',
        'Custom-Header-2': 'Value2',
        'Custom-Header-3': 'Value3',
        'Custom-Header-4': 'Value4',
        'Custom-Header-5': 'Value5',
        'Custom-Header-6': 'Value6',
        'Custom-Header-7': 'Value7',
        'Custom-Header-8': 'Value8',
        'Custom-Header-9': 'Value9',
        'Custom-Header-10': 'Value10',
        'Custom-Header-11': 'Value11',
        'Custom-Header-12': 'Value12',
      };

      try {
        // Pass the phoneNumber and customHeaders to the service
        Map<String, dynamic> apiResponse = await _authService.sendOtpAndCheckNumber(phoneNumber, customHeaders);

        print('\n--- API Response Details ---');
        print('Message: ${apiResponse['message']}');
        print('Status: ${apiResponse['status']}');
        print('--------------------------\n');

        if (apiResponse['status'] == true) { // Check for status true for success
          // Navigate to OTP screen only on successful OTP send
          Navigator.pushNamed(context, Routes.OTP);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('OTP sent successfully to: $phoneNumber')),
          );
        } else {
          // Handle cases where status is false but no DioException was thrown
          String message = apiResponse['message'] ?? 'Phone number not found or OTP could not be sent.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      } on DioException catch (e) {
        // Handle Dio errors (network issues, API-specific errors like 4xx, 5xx)
        String errorMessage = 'Failed to connect to the server. Please check your internet connection.';
        if (e.response != null) {
          // Try to parse error message from API response if available
          if (e.response!.data is Map<String, dynamic> && e.response!.data.containsKey('message')) {
            errorMessage = e.response!.data['message'];
          } else {
            errorMessage = 'API error: ${e.response!.statusCode} - ${e.response!.statusMessage}';
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
        print('Error during phone number check: $e');
      } catch (e) {
        // Handle any other unexpected errors
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred. Please try again.')),
        );
        print('Unexpected error: $e');
      } finally {
        setState(() {
          _isLoading = false; // Hide loading indicator
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.s24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppSize.s20),
                Text(
                  AppStrings.forgetPassword,
                  style: TextStyle(
                    fontSize: AppSize.s32,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                ),
                const SizedBox(height: AppSize.s60),
                TextFormField(
                  controller: _PhoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: AppStrings.MobileNumberHint,
                    hintStyle: TextStyle(color: ColorManager.grey5),
                    filled: true,
                    fillColor: ColorManager.lightBlueBackground,
                    contentPadding: const EdgeInsets.symmetric(vertical: AppSize.s16, horizontal: AppSize.s16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number'; // Field is required
                    }

                    // You might want to add more robust phone number validation here
                    // based on your backend's expected format (e.g., regex for international numbers)
                    if (value.length < 7) {
                      return 'Phone number must be at least 7 digits long';
                    }

                    return null;
                  },
                ),
                SizedBox(height: AppSize.s32),
                SizedBox(
                  width: double.infinity,
                  height: AppSize.s60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onContinuePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                      AppStrings.continueText,
                      style: TextStyle(
                        fontSize: AppSize.s16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDot(isActive: true),
                      const SizedBox(width: AppSize.s12),
                      _buildDot(isActive: false),
                      const SizedBox(width:AppSize.s12),
                      _buildDot(isActive: false),
                    ],
                  ),
                ),
                const SizedBox(height: AppSize.s24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDot({required bool isActive}) {
    return Container(
      width: AppSize.s32,
      height: 4,
      decoration: BoxDecoration(
        color: isActive ? ColorManager.blue : ColorManager.grey5,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}