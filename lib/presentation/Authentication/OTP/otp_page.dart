// otp_page.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import flutter_riverpod
import '../../resources/color_manager.dart';
import '../../resources/strings_manager.dart';
import '../../resources/values_manager.dart';
import '../Login/auth_service-login.dart';
import 'otp_service.dart';

class OTPPage extends ConsumerStatefulWidget { // Change to ConsumerStatefulWidget
  final String phoneNumber;
  final String? fcmToken;

  const OTPPage({super.key, required this.phoneNumber, this.fcmToken});

  @override
  ConsumerState<OTPPage> createState() => _OTPPageState(); // Change to ConsumerState
}

class _OTPPageState extends ConsumerState<OTPPage> { // Change to ConsumerState
  final List<TextEditingController> _otpControllers =
  List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
  List.generate(6, (index) => FocusNode());

  late OTPLogic _otpLogic;

  @override
  void initState() {
    super.initState();
    // Access authService using ref.read since initState is not a build method
    final authService = ref.read(authServiceProvider);

    _otpLogic = OTPLogic(
      context: context,
      otpControllers: _otpControllers,
      otpFocusNodes: _otpFocusNodes,
      phone: widget.phoneNumber,
      fcmToken: widget.fcmToken,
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
      onResetPasswordPressed: _otpLogic.onResetPasswordPressed,
      onResendOTPTapped: _otpLogic.onResendOTPTapped,
      onRegistrationOTPPressed:_otpLogic.onRegistrationOtpPressed,
    );
  }
}


class OTPUI extends StatelessWidget {
  final List<TextEditingController> otpControllers;
  final List<FocusNode> otpFocusNodes;
  final void Function(String, int) onOTPChanged;
  final VoidCallback onResetPasswordPressed;
  final VoidCallback onResendOTPTapped;
  final VoidCallback onRegistrationOTPPressed;


  const OTPUI({
    super.key,
    required this.otpControllers,
    required this.otpFocusNodes,
    required this.onOTPChanged,
    required this.onResetPasswordPressed,
    required this.onResendOTPTapped,
    required this.onRegistrationOTPPressed,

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
                // Title
                Text(
                  "Enter_OTP".tr(),
                  style: TextStyle(
                    fontSize: 32.0,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8.0),
                // Instructions
                Text(
                  "Enter_the_OTP_code_we_just_sent_you_on_your_registered_Phone_number".tr(),
                  style: TextStyle(
                    fontSize: 16.0,
                    color: ColorManager.darkGreyBlue,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60.0),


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
                                borderSide: BorderSide(color: ColorManager.blue, width: 2.0),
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

                // Reset Password Button
                SizedBox(
                  width: double.infinity,
                  height: 60.0,
                  child: ElevatedButton(
                    onPressed: onResetPasswordPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Reset_Password".tr(),
                      style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                // OTP Sent Confirmation
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded, color: ColorManager.blue, size: 20),
                    const SizedBox(width: 8.0),
                    Flexible(
                      child: Text(
                        "OTP_Sent_Kindly_check_you_phone".tr(),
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
                      "Did_get_OTP".tr(),
                      style: TextStyle(
                        fontSize: 16.0,
                        color: ColorManager.darkGreyBlue,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onResendOTPTapped,
                      child: Text(
                        "Resend_OTP".tr(),
                        style: TextStyle(
                          fontSize: 16.0,
                          color: ColorManager.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDot(isActive: false),
                      const SizedBox(width: 12),
                      _buildDot(isActive: true),
                      const SizedBox(width: 12),
                      _buildDot(isActive: false),

                    ],
                  ),
                ),
                const SizedBox(height: 24.0),
              ],
            ),
          ),

        ),      ),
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