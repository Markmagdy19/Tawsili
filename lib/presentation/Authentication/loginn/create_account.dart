import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/Authentication/Login/auth_service.dart';
import 'package:tawsilii/presentation/resources/assets_manager.dart';

import '../../common/my_button.dart';
import '../../common/my_text_field.dart';
import '../../common/square_tile.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    emailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void signUserIn() {
    print('Signing in with: ${usernameController.text}, ${passwordController.text}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: const Icon(Icons.lock, size: 80),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Sign Up',
                      style: TextStyle(
                        color: Colors.grey[700],fontWeight: FontWeight.bold,
                        fontSize: 26,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    MyTextField(
                      controller: phoneController,
                      hintText: 'phone Number',
                      obscureText: false,
                    ),
                    const SizedBox(height: 8),

                    MyTextField(
                      controller: usernameController,
                      hintText: 'Username',
                      obscureText: false,
                    ),
                    const SizedBox(height: 8),
                    MyTextField(
                      controller: emailController,
                      hintText: 'Email',
                      obscureText: false,
                    ),

                    MyTextField(
                      controller: passwordController,
                      hintText: 'Password',
                      obscureText: true,
                    ),


                    const SizedBox(height: 20),
                    MyButton(onTap: signUserIn),

                    const SizedBox(height: 20),


                    const SizedBox(height: 30), // Added bottom padding
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}