import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:tawsilii/presentation/Authentication/Register/register_controller.dart';


class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  String _selectedCountryCode = '+1';

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Widget _buildInputField(TextEditingController controller, String label,
      {bool isPassword = false, void Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerControllerProvider);
    final notifier = ref.read(registerControllerProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.person_add_alt_1_rounded, size: 70, color: Colors.teal),
              const SizedBox(height: 10),
              const Text(
                'Create Your Account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 30),

              _buildInputField(
                firstNameController,
                'First Name',
                onChanged: (val) => notifier.updateName(val.trim()),
              ),
              const SizedBox(height: 12),

              _buildInputField(
                lastNameController,
                'Last Name',
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  CountryCodePicker(
                    onChanged: (code) {
                      setState(() {
                        _selectedCountryCode = code.dialCode ?? '+1';
                      });
                      final fullPhone = '$_selectedCountryCode${phoneController.text.trim()}';
                      notifier.updatePhoneNumber(fullPhone);
                    },
                    initialSelection: 'SA',
                    favorite: ['+966', 'SA', '+20', 'EG'],
                    showCountryOnly: false,
                    alignLeft: false,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: (value) {
                        final fullPhone = '$_selectedCountryCode$value';
                        notifier.updatePhoneNumber(fullPhone);
                      },
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildInputField(
                emailController,
                'Email',
                onChanged: (val) => notifier.updateEmail(val.trim()),
              ),
              const SizedBox(height: 12),

              _buildInputField(
                passwordController,
                'Password',
                isPassword: true,
                onChanged: (val) => notifier.updatePassword(val.trim()),
              ),
              const SizedBox(height: 12),

              _buildInputField(
                confirmPasswordController,
                'Confirm Password',
                isPassword: true,
                onChanged: (val) => notifier.updateConfirmPassword(val.trim()),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () async {
                  await notifier.sendOtp(context);
                  final updatedState = ref.read(registerControllerProvider);
                  updatedState.when(
                    data: (_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("OTP sent to ${notifier.phoneNumber}")),

                      );
                    },
                    error: (error, _) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error: $error")),
                      );
                    },
                    loading: () {},
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Send OTP Code', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
