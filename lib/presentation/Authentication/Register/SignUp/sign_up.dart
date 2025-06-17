// lib/presentation/sign_up/sign_up_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tawsilii/presentation/resources/values_manager.dart';
import 'package:tawsilii/presentation/resources/assets_manager.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:tawsilii/presentation/resources/strings_manager.dart';

import '../../Login/auth_service-login.dart';
import '../../Login/login_page.dart';
import 'auth_service.dart';
import 'otp_registration.dart';


class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key}); // Removed required phoneNumber here as it's not passed to SignUpScreen itself

  @override
  ConsumerState<SignUpScreen> createState() => SignUpScreenState();
}

class SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final PhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    PhoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (_formKey.currentState!.validate() && _agreedToTerms) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Creating account...', style: TextStyle(fontFamily: 'Poppins'))), // Added font family
      );

      await ref.read(signUpProvider.notifier).signUp(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        phone: PhoneController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      final state = ref.read(signUpProvider);

      if (state.isSignedUp && mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        // Here, the API response's success message is within state.message if your notifier passed it.
        // For direct output, we'll print what we know:
        print('API Response Status: SUCCESS');
        print('API Response Message: Registration successful!'); // Assuming the notifier sets isSignedUp on success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful! Redirecting...', style: TextStyle(fontFamily: 'Poppins'))), // Added font family
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  OTPPageRegistration(phoneNumber: PhoneController.text)), // Pass phoneNumber here
        );
      } else if (state.error != null && mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        print('API Response Status: FAILED');
        print('API Response Message: ${state.error!}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${state.error!}', style: const TextStyle(fontFamily: 'Poppins'))), // Added font family
        );
      }
    } else if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the Terms of Service and Privacy Policy.', style: TextStyle(fontFamily: 'Poppins'))), // Added font family
      );
    }
  }

  void _navigateToSignIn() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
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
              mainAxisAlignment: MainAxisAlignment.start,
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
                    fontFamily: 'Poppins', // Added font family
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSocialSignInButtons(AuthService AuthService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSocialSignInButton(
            backgroundColor: ColorManager.lightBlueBackground,
            label: 'Apple',
            icon: const Icon(FontAwesomeIcons.apple, color: Colors.black, size: 20),
            onPressed: () => AuthService.signInWithApple,


            textColor: ColorManager.darkGreyBlue,
          ),
          const SizedBox(width: 15.0),
          _buildSocialSignInButton(
            backgroundColor: ColorManager.lightBlueBackground,
            label: 'Google',
            icon: Image.asset(ImageAssets.google, height: 20.0),
            onPressed: () => AuthService.handleGoogleBtnClick(context),
            textColor: ColorManager.darkGreyBlue,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signUpState = ref.watch(signUpProvider);
    final authService = ref.read(authServiceProvider);
    return
      //   PopScope(
      //     canPop: false,
      //     onPopInvoked: (didPop) {
      //       if (!didPop) {
      //         SystemNavigator.pop();
      //       }
      //     },
      //     child:
      Scaffold(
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
                    SizedBox(height: AppSize.s50),
                    Text(
                      AppStrings.SignUp,
                      style: TextStyle(
                        fontSize: AppSize.s32,
                        fontWeight: FontWeight.w600,
                        color: ColorManager.blue,
                        fontFamily: 'Poppins', // Added font family
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.welcomeMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppSize.s14,
                        color: ColorManager.darkGreyBlue,
                        fontFamily: 'Poppins', // Added font family
                      ),
                    ),
                    SizedBox(height: AppSize.s88),

                    // Name Field
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(

                            controller: _firstNameController,
                            keyboardType: TextInputType.text,
                            style: const TextStyle(fontFamily: 'Poppins'), // Added font family for input text
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: ColorManager.lightBlueBackground,
                              hintText: 'First Name',
                              hintStyle: const TextStyle(fontFamily: 'Poppins'), // Added font family for hint text
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0), // Apply to default border
                                borderSide: BorderSide.none, // Or specify your desired border style
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0), // Apply to enabled border
                                borderSide: BorderSide.none, // Or specify your desired border style
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your first name'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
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
                            style: const TextStyle(fontFamily: 'Poppins'), // Added font family for input text
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: ColorManager.lightBlueBackground,
                              hintText: 'Last Name',
                              hintStyle: const TextStyle(fontFamily: 'Poppins'), // Added font family for hint text
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0), // Apply to default border
                                borderSide: BorderSide.none, // Or specify your desired border style
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0), // Apply to enabled border
                                borderSide: BorderSide.none, // Or specify your desired border style
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your last name'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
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
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(fontFamily: 'Poppins'), // Added font family for input text
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: ColorManager.lightBlueBackground,
                        hintText: AppStrings.phoneNumber,
                        hintStyle: const TextStyle(fontFamily: 'Poppins'), // Added font family for hint text
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to default border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to enabled border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        if (!RegExp(r'^\+?[0-9]{10,}$').hasMatch(value)) {
                          return 'Please enter a valid phone number'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontFamily: 'Poppins'), // Added font family for input text
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: ColorManager.lightBlueBackground,
                        hintText: 'Email',
                        hintStyle: const TextStyle(fontFamily: 'Poppins'), // Added font family for hint text
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to default border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to enabled border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                          return 'Please enter a valid email address'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(fontFamily: 'Poppins'), // Added font family for input text
                      decoration: InputDecoration(
                        hintText: AppStrings.password,
                        hintStyle: const TextStyle(fontFamily: 'Poppins'), // Added font family for hint text
                        filled: true,
                        fillColor: ColorManager.lightBlueBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to default border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to enabled border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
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
                          return 'Please enter your password'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Confirm Password Field
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      style: const TextStyle(fontFamily: 'Poppins'), // Added font family for input text
                      decoration: InputDecoration(
                        hintText: 'Confirm Password',
                        hintStyle: const TextStyle(fontFamily: 'Poppins'), // Added font family for hint text
                        filled: true,
                        fillColor: ColorManager.lightBlueBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to default border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0), // Apply to enabled border
                          borderSide: BorderSide.none, // Or specify your desired border style
                        ),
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
                          return 'Please confirm your password'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match'; // This text will also implicitly use the default app font, or you can explicitly set it if it's a separate widget
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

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
                                fontFamily: 'Poppins'), // Added font family
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),


                    buildSocialSignInButtons(authService),
                    const SizedBox(height: 20),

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
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: 'I agree to the ',
                              style: TextStyle(color: ColorManager.darkGreyBlue, fontSize: AppSize.s12, fontFamily: 'Poppins'), // Added font family
                              children: [
                                TextSpan(
                                  text: AppStrings.termsOfService,
                                  style: TextStyle(
                                    color: ColorManager.blue,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    fontFamily: 'Poppins', // Added font family
                                  ),
                                ),
                                const TextSpan(text: ' and ', style: TextStyle(fontFamily: 'Poppins')), // Added font family
                                TextSpan(
                                  text: AppStrings.privacyPolicy,
                                  style: TextStyle(
                                    color: ColorManager.blue,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    fontFamily: 'Poppins', // Added font family
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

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
                          elevation: 0,
                        ),
                        onPressed: signUpState.isLoading || !_agreedToTerms
                            ? null
                            : _createAccount,
                        child: signUpState.isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                          AppStrings.createAccount,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: AppSize.s18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins', // Added font family
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSize.s16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.doYouHaveAccount,
                          style: TextStyle(color: ColorManager.black, fontFamily: 'Poppins'), // Added font family
                        ),
                        TextButton(
                          onPressed: _navigateToSignIn,
                          child: Text(
                            AppStrings.SignIn,
                            style: TextStyle(
                              color: ColorManager.blue,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins', // Added font family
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
      );
  }
}