// otp_registration.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import flutter_riverpod
import '../../../resources/color_manager.dart';
import '../../../resources/strings_manager.dart';
import '../../../resources/values_manager.dart'; // Make sure this is imported if AppSize is used
import '../../Login/auth_service-login.dart';
import '../../OTP/otp_service.dart'; // Make sure this path is correct

class OTPPageRegistration extends ConsumerStatefulWidget { // Change to ConsumerStatefulWidget
  final String phoneNumber;
  const OTPPageRegistration({super.key, required this.phoneNumber});

  @override
  ConsumerState<OTPPageRegistration> createState() => _OTPPageRegistrationState(); // Change to ConsumerState
}

class _OTPPageRegistrationState extends ConsumerState<OTPPageRegistration> { // Change to ConsumerState
  final List<TextEditingController> _otpControllers =
  List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
  List.generate(6, (index) => FocusNode());

  late OTPLogic _otpLogic;

  @override
  void initState() {
    super.initState();
    // Access authService using ref.read since initState is not a build method
    final authService = ref.read(authServiceProvider); // Get AuthService from provider

    _otpLogic = OTPLogic(
      context: context,
      otpControllers: _otpControllers,
      otpFocusNodes: _otpFocusNodes,
      phone: widget.phoneNumber,
      authService: authService, // Pass the authService here
    );
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OTPUI(
      otpControllers: _otpControllers,
      otpFocusNodes: _otpFocusNodes,
      onOTPChanged: _otpLogic.onOTPChanged,
      onVerifyOTPPressed: _otpLogic.onRegistrationOtpPressed,
      onResendOTPTapped: _otpLogic.onResendOTPTapped,
      onResetPasswordPressed: _otpLogic.onResetPasswordPressed,
    );
  }
}

class OTPUI extends StatelessWidget {
  final List<TextEditingController> otpControllers;
  final List<FocusNode> otpFocusNodes;
  final void Function(String, int) onOTPChanged;
  final VoidCallback onVerifyOTPPressed;
  final VoidCallback onResendOTPTapped;
  final VoidCallback onResetPasswordPressed;

  const OTPUI({
    super.key,
    required this.otpControllers,
    required this.otpFocusNodes,
    required this.onOTPChanged,
    required this.onVerifyOTPPressed,
    required this.onResendOTPTapped,
    required this.onResetPasswordPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20.0),
                Text(
                  AppStrings.enterOTP,
                  style: TextStyle(
                    fontSize: 32.0,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8.0),
                Text(
                  AppStrings.otpInstructions,
                  style: TextStyle(
                    fontSize: 16.0,
                    color: ColorManager.darkGreyBlue,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60.0),

                // OTP Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: SizedBox(
                          height: 60,
                          child: TextFormField(
                            controller: otpControllers[index],
                            focusNode: otpFocusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(1),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: ColorManager.lightBlueBackground,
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
                                borderSide:
                                BorderSide(color: ColorManager.blue, width: 2.0),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (value) => onOTPChanged(value, index),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24.0),

                SizedBox(
                  width: double.infinity,
                  height: 60.0,
                  child: ElevatedButton(
                    onPressed: onVerifyOTPPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      AppStrings.verify,
                      style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: ColorManager.blue, size: 20),
                    const SizedBox(width: 8.0),
                    Flexible(
                      child: Text(
                        AppStrings.otpSentConfirmation,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: ColorManager.darkGreyBlue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.didnTGetOTP,
                      style: TextStyle(
                        fontSize: 16.0,
                        color: ColorManager.darkGreyBlue,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onResendOTPTapped,
                      child: Text(
                        AppStrings.resendOTP,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: ColorManager.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}