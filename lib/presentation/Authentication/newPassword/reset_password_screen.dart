import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../../resources/values_manager.dart';

import 'Auth_service.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String? phone; // Add this to receive the phone number

  const ResetPasswordScreen({super.key, this.phone}); // Update the constructor

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _passwordsMatch = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_checkPasswordsMatch);
    _confirmPasswordController.addListener(_checkPasswordsMatch);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // You can access widget.phone here if needed for initial setup
      print('Phone received in ResetPasswordScreen: ${widget.phone}');
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _checkPasswordsMatch() {
    setState(() {
      _passwordsMatch = _passwordController.text == _confirmPasswordController.text &&
          _passwordController.text.isNotEmpty && _confirmPasswordController.text.isNotEmpty;
    });
  }

  void _submitPasswordReset() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please correct the errors in the form.'),
          backgroundColor: ColorManager.red,
        ),
      );
      return;
    }

    if (!_passwordsMatch) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Passwords do not match.'),
          backgroundColor: ColorManager.red,
        ),
      );
      return;
    }

    if (widget.phone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Phone number not available. Please go back and try again.'),
          backgroundColor: ColorManager.red,
        ),
      );
      return;
    }

    ref.read(resetPasswordNotifierProvider.notifier).submitPasswordReset(
      _passwordController.text,
      _confirmPasswordController.text,
      widget.phone!, // Pass the phone number here
    );
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve the phone number from arguments if it wasn't passed directly
    // This handles cases where the screen might be navigated to without a direct argument
    final String? phoneFromArguments = ModalRoute.of(context)?.settings.arguments as String?;
    final String? currentPhone = widget.phone ?? phoneFromArguments;

    final resetPasswordState = ref.watch(resetPasswordNotifierProvider);
    ref.listen<ResetPasswordState>(resetPasswordNotifierProvider, (previousState, newState) {
      print('Previous state isSuccess: ${previousState?.isSuccess}, message: ${previousState?.message}');
      print('New state isSuccess: ${newState.isSuccess}, message: ${newState.message}');
      if (newState.message != null && newState.message!.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newState.message!),
            backgroundColor: newState.isSuccess == true ? ColorManager.blue : ColorManager.red,
          ),
        );

        if (newState.isSuccess == true) {
          print('Password reset successful! Navigating to HomeRoute.');
          if (mounted) {
            Navigator.pushReplacementNamed(context, Routes.loginRoute).then((_) {
              ref.read(resetPasswordNotifierProvider.notifier).resetMessage();
            });
          }
        } else {
          print('Password reset failed: ${newState.message}');
          if (mounted) { // Only reset message if the widget is still mounted
            ref.read(resetPasswordNotifierProvider.notifier).resetMessage();
          }
        }
      }
    });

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
                  "Reset_Password".tr(),
                  style: TextStyle(
                    fontSize: AppSize.s32,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                ),
                const SizedBox(height: AppSize.s40),
                _buildPasswordField(
                  controller: _passwordController,
                  hintText: 'New_Password'.tr(),
                  obscureText: _obscurePassword,
                  toggleObscure: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                const SizedBox(height: AppSize.s16),
                _buildPasswordField(
                  controller: _confirmPasswordController,
                  hintText: "Confirm_Password".tr(),
                  obscureText: _obscureConfirmPassword,
                  toggleObscure: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                if (_passwordsMatch && _confirmPasswordController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSize.s8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(Icons.check, color: ColorManager.green, size: AppSize.s18),
                        const SizedBox(width: AppSize.s4),
                        Text(
                          "Passwords_match".tr(),
                          style: TextStyle(color: ColorManager.green, fontSize: AppSize.s14),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSize.s40),
                SizedBox(
                  height: AppSize.s50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: resetPasswordState.isSubmitting || !_passwordsMatch
                        ? null
                        : _submitPasswordReset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSize.s12),
                      ),
                    ),
                    child: resetPasswordState.isSubmitting
                        ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: AppSize.s20,
                          height: AppSize.s20,
                          child: CircularProgressIndicator(
                            color: ColorManager.white,
                            strokeWidth: AppSize.s2,
                          ),
                        ),
                        const SizedBox(width: AppSize.s10),
                        Text(
                          "Submitting".tr(),
                          style: TextStyle(fontSize: AppSize.s16, color: ColorManager.white),
                        ),
                      ],
                    )
                        : Text(
                      'Submit'.tr(),
                      style: TextStyle(fontSize: AppSize.s16, color: ColorManager.white),
                    ),
                  ),
                ),
                const Spacer(),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDot(isActive: false),
                      const SizedBox(width: AppSize.s12),
                      _buildDot(isActive: false),
                      const SizedBox(width: AppSize.s12),
                      _buildDot(isActive: true),
                    ],
                  ),
                ),
                const SizedBox(height: AppSize.s20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool obscureText,
    required VoidCallback toggleObscure,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.grey5,
        borderRadius: BorderRadius.circular(AppSize.s12),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintText: hintText,
          filled: true,
          fillColor: ColorManager.lightBlueBackground,
          border: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
          ),
          enabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
          suffixIcon: IconButton(
            icon: Icon(
              obscureText
                  ? Icons.visibility_off_outlined
                  : Icons.visibility,
            ),
            onPressed: toggleObscure,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Please_enter_your_password".tr();
          }
          if (value.length < 6) {
            return "Password_must_be_at_least_6_characters".tr();
          }
          return null;
        },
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