import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tawsilii/presentation/resources/values_manager.dart';
import '../../../resources/assets_manager.dart';
import '../../../resources/color_manager.dart';
import '../../../resources/strings_manager.dart';

import 'package:dio/dio.dart';

import '../../Login/auth_service-login.dart';
import '../../Login/login_page.dart';
import 'otp_registration.dart';




class SignUpState {
  final bool isLoading;
  final String? error;
  final bool isSignedUp;

  SignUpState({this.isLoading = false, this.error, this.isSignedUp = false});

  SignUpState copyWith({bool? isLoading, String? error, bool? isSignedUp}) {
    return SignUpState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // error is not nullable, so pass null to clear
      isSignedUp: isSignedUp ?? this.isSignedUp,
    );
  }
}

class SignUpNotifier extends StateNotifier<SignUpState> {
  final AuthService _signUpAuthService;

  SignUpNotifier(this._signUpAuthService) : super(SignUpState());

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String email, // Added email
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = Dio();
      // Simulate an API call
      await Future.delayed(const Duration(seconds: 2));
      print('Signing up with:');
      print('First Name: $firstName');
      print('Last Name: $lastName');
      print('Phone: $phone');
      print('Email: $email'); // Print email
      print('Password: $password');


      state = state.copyWith(isLoading: false, isSignedUp: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString(), isSignedUp: false);
    }
  }
}

final AuthServiceProvider = Provider((ref) => AuthService(ref.read(dioProvider)));
final signUpProvider = StateNotifierProvider<SignUpNotifier, SignUpState>(
      (ref) => SignUpNotifier(ref.read(AuthServiceProvider)),
);


class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, required phoneNumber});

  @override
  ConsumerState<SignUpScreen> createState() => SignUpScreenState();
}

class SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final PhoneController = TextEditingController();
  final _emailController = TextEditingController(); // New: Email controller
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController(); // New: Confirm Password controller
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true; // New: For confirm password visibility
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    PhoneController.dispose();
    _emailController.dispose(); // Dispose email controller
    _passwordController.dispose();
    _confirmPasswordController.dispose(); // Dispose confirm password controller
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (_formKey.currentState!.validate() && _agreedToTerms) {
      await ref.read(signUpProvider.notifier).signUp(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        phone: PhoneController.text,
        email: _emailController.text, // Pass email to the signUp method
        password: _passwordController.text,
      );

      final state = ref.read(signUpProvider);

      if (state.isSignedUp && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  OTPPageRegistration()),
        );
      } else if (state.error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error!)),
        );
      }
    } else if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the Terms of Service and Privacy Policy.')),
      );
    }
  }

  void _navigateToSignIn() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()), // Assuming SignInScreen exists
    );
  }

  Widget _buildSocialSignInButton({
    required String label,
    required Widget icon,
    required VoidCallback onPressed,
    Color backgroundColor = Colors.transparent,
    Color textColor = Colors.black,
    Color? borderColor,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10.0),
          border: borderColor != null ? Border.all(color: borderColor) : null,
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start, // Center contents
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Center(child: icon),
                ),
                const SizedBox(width: 8.0),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.normal,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSocialSignInButtons(AuthService authService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSocialSignInButton(
            backgroundColor: ColorManager.lightBlueBackground,
            label: 'Apple',
            icon: const Icon(FontAwesomeIcons.apple, color: Colors.black, size: 20),
            onPressed: () {
              print('Sign in with Apple');
              // Implement Apple sign-in logic here
            },
            textColor: ColorManager.darkGreyBlue,
          ),
          const SizedBox(width: 15.0),
          _buildSocialSignInButton(
            backgroundColor: ColorManager.lightBlueBackground,
            label: 'Google',
            icon: Image.asset(ImageAssets.google, height: 20.0),
            onPressed: () => authService.handleGoogleBtnClick(context),
            textColor: ColorManager.darkGreyBlue,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signUpState = ref.watch(signUpProvider);
    final signUpAuthService = ref.read(AuthServiceProvider); // Get the signup service
    return PopScope( // Use PopScope for newer Flutter versions (Flutter 3.16+)
        canPop: false, // Prevent default back navigation
        onPopInvoked: (didPop) {
          if (!didPop) {
            // If the pop gesture was not handled by other means, close the app
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: AppSize.s50), // Added top spacing
                      Text(
                        AppStrings.SignUp, // Changed to Sign Up
                        style: TextStyle(
                          fontSize: AppSize.s32,
                          fontWeight: FontWeight.w600,
                          color: ColorManager.blue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.welcomeMessage,
                        textAlign: TextAlign.center, // Center the welcome message
                        style: TextStyle(
                          fontSize: AppSize.s14,
                          color: ColorManager.darkGreyBlue,
                        ),
                      ),
                      SizedBox(height: AppSize.s88), // Spacing before text fields

                      // Name Field
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: ColorManager.lightBlueBackground,
                                hintText: 'First Name',
                                border: InputBorder.none,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                                ),
                                enabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your first name';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: ColorManager.lightBlueBackground,
                                hintText: 'Last Name',
                                border: InputBorder.none,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                                ),
                                enabledBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your last name';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Phone Number
                      TextFormField(
                        controller: PhoneController,
                        keyboardType: TextInputType.phone, // Changed to phone
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: ColorManager.lightBlueBackground,
                          hintText: AppStrings.phoneNumber,
                          border: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                          ),
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          if (!RegExp(r'^\+?[0-9]{10,}$').hasMatch(value)) {
                            return 'Please enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // New: Email Field
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: ColorManager.lightBlueBackground,
                          hintText: 'Email',
                          border: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                          ),
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: AppStrings.password,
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
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // New: Confirm Password Field
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: InputDecoration(
                          hintText: 'Confirm Password',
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
                              _obscureConfirmPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 30), // Spacing before Or divider

                      // Divider
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              AppStrings.or,
                              style: TextStyle(
                                  color: ColorManager.black,
                                  fontSize: AppSize.s14,
                                  fontFamily: 'Poppins'),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Social login - Using the new function
                      buildSocialSignInButtons(signUpAuthService), // Pass the signup service

                      const SizedBox(height: 20), // Spacing before terms checkbox

                      // Terms and Privacy Policy Checkbox
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: _agreedToTerms,
                            onChanged: (bool? newValue) {
                              setState(() {
                                _agreedToTerms = newValue ?? false;
                              });
                            },
                            activeColor: ColorManager.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4), // Slightly rounded square
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: 'I agree to the ',
                                style: TextStyle(color: ColorManager.darkGreyBlue, fontSize: AppSize.s12),
                                children: [
                                  TextSpan(
                                    text: AppStrings.termsOfService,
                                    style: TextStyle(
                                      color: ColorManager.blue,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline, // Underline for link
                                    ),
                                    // Add actual onTap for navigation if needed
                                    // recognizer: TapGestureRecognizer()..onTap = () { /* navigate to terms */ },
                                  ),
                                  const TextSpan(text: ' and '),
                                  TextSpan(
                                    text: AppStrings.privacyPolicy,
                                    style: TextStyle(
                                      color: ColorManager.blue,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline, // Underline for link
                                    ),
                                    // Add actual onTap for navigation if needed
                                    // recognizer: TapGestureRecognizer()..onTap = () { /* navigate to privacy policy */ },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30), // Spacing before Create Account button

                      // Create Account Button
                      SizedBox(
                        width: double.infinity,
                        height: AppSize.s60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0, // No shadow as in the image
                          ),
                          onPressed: signUpState.isLoading || !_agreedToTerms ? null : _createAccount, // Disable if loading or terms not agreed
                          child: Text(
                            AppStrings.createAccount, // Changed to Create Account
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: AppSize.s18,
                              fontWeight: FontWeight.bold, // Bold as in the image
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSize.s16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppStrings.doYouHaveAccount, // Changed string
                            style: TextStyle(color: ColorManager.black),
                          ),
                          TextButton(
                            onPressed: _navigateToSignIn,
                            child: Text(
                              AppStrings.SignIn,
                              style: TextStyle(
                                color: ColorManager.blue,
                                fontWeight: FontWeight.bold,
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
          ),
        )
    );
  }
}