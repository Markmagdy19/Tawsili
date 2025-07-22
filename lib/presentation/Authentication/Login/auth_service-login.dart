import 'dart:io';
import 'dart:developer';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
// Note: firebase_messaging and device_info_plus imports are not directly needed here,
// as the values will be passed as parameters. They are typically used in the UI layer.


import '../../../app/constants.dart';
import '../../../app/utils.dart';
import '../../Home/Home_screen.dart';
import '../../profile_setup/welcome_profile/welcome_profile_screen.dart';

class APIs {
  static FirebaseAuth auth = FirebaseAuth.instance;
  // Common headers for _dio in APIs class
  static final Dio _dio = Dio(BaseOptions(
    followRedirects: true,
    maxRedirects: 5,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // 'Host' and 'Content-Length' are handled automatically by Dio/HttpClient
      // 'User-Agent' is often set automatically, but can be customized if needed
      // 'Accept-Encoding' is typically handled automatically for compression
      // 'Connection' is typically handled automatically for keep-alive
      // 'Accept-Language' can be added if localization is relevant for API responses
      // 'Accept-Language': Platform.localeName.replaceAll('_', '-'), // Example
    },
  ));

  Stream<User?> authStateChanges() => auth.authStateChanges();
  String getUserEmail() => auth.currentUser?.email ??"User";


  static Future<bool> userExists() async {
    await Future.delayed(const Duration(seconds: 1));
    final user = auth.currentUser;
    if (user == null) {
      log('APIs.userExists: No current user logged in.');
      return false;
    }

    try {
      final response = await _dio.get('${Constants.baseUrl}/v1/users/${user.uid}/exists');
      log('APIs.userExists: Checking for user with UID: ${user.uid}. Status: ${response.statusCode}');
      return response.statusCode == 200 && response.data['exists'] == true;
    } on DioException catch (e) {
      log('Error checking user existence via API: ${e.message}');
      return false;
    }
  }


  static Future<void> createUser() async {
    await Future.delayed(const Duration(seconds: 1));
    final user = auth.currentUser;
    if (user == null) {
      log('APIs.createUser: No current user to create a profile for.');
      return;
    }

    try {
      await _dio.post('${Constants.baseUrl}/v1/users', data: {
        'uid': user.uid,
        'email': user.email,
        'name': user.displayName,
        // Add other initial user data
      });
      log('APIs.createUser: User profile created for UID: ${user.uid} via API.');
    } on DioException catch (e) {
      log('Error creating user profile via API: ${e.message}');
    }
  }
}


final dioProvider = Provider((ref) => Dio(BaseOptions(
  followRedirects: true,
  maxRedirects: 5,
  // Common headers for dioProvider
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // 'Host', 'Content-Length', 'User-Agent', 'Accept-Encoding', 'Connection'
    // are largely handled automatically by Dio/HttpClient or are best left as defaults.
    // 'Accept-Language': Platform.localeName.replaceAll('_', '-'), // Example, if needed
  },
)));

class AuthService {
  final Dio _dio;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AuthService(this._dio);


  Future<void> handleGoogleBtnClick(BuildContext context) async {
    Dialogs.showProgressBar(context);
    try {
      final UserCredential? userCredential = await _signInWithGoogle(context);
      Navigator.pop(context); // Dismiss progress bar

      if (userCredential != null) {
        log('User: ${userCredential.user?.uid}');
        log('User Email: ${userCredential.user?.email}');

        if (await APIs.userExists()) {
          if (context.mounted) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) =>  HomeScreen()));
          }
        } else {
          await APIs.createUser();
          if (context.mounted) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => WelcomeScreen()));
          }
        }
      }
    } catch (error) {
      log('Error during Google Sign-In: $error');
      if (context.mounted) {
        Dialogs.showSnackbar(context, 'Failed to sign in with Google');
      }
      Navigator.pop(context);
    }
  }

  Future<UserCredential?> _signInWithGoogle(BuildContext context) async {
    try {
      // Simplified internet connection check
      final result = await InternetAddress.lookup('example.com');
      if (result.isEmpty || result[0].rawAddress.isEmpty) {
        throw const SocketException('No internet connection');
      }

      // Start Google Sign-In process
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Sign in aborted by user',
        );
      }

      final GoogleSignInAuthentication googleAuth = await googleUser
          .authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } catch (e) {
      log('_signInWithGoogle error: $e'); // Improved logging
      if (context.mounted) {
        String errorMessage = 'Something Went Wrong (Check Internet!)';
        if (e is SocketException) {
          errorMessage = 'No internet connection';
        } else if (e is FirebaseAuthException) {
          errorMessage = e.message ?? 'Firebase Auth error';
        }
        Dialogs.showSnackbar(context, errorMessage); // Improved error messages
      }
      return null;
    }
  }

// Inside AuthService.login method
  Future<void> login(String phoneNumber, String password, {String? fcmToken, String? deviceName}) async {
    try {
      log('⏳ Attempting login with phone: $phoneNumber');

      final url = '${Constants.baseUrl1}/client/auth/login';
      log('🌐 Sending request to: $url');
      log(
        '📦 Request payload: {phone: $phoneNumber, password: ******, fcm_token: $fcmToken, device_name: $deviceName}', // Corrected log for phone field
      );

      final response = await _dio.post(
        url,
        data: {
          'phone': phoneNumber, // <<<<----- CHANGE MADE HERE: Changed 'phone_number' to 'phone'
          'password': password,
          'fcm_token': fcmToken,
          'device_name': deviceName,
        },
      );

      log('✅ Response received - Status Code: ${response.statusCode}');
      log('📦 Response data: ${response.data}');

      if (response.statusCode != 200) {
        log('❌ Login failed - Status code: ${response.statusCode}');
        log('🔍 Response data: ${response.data}');
        throw Exception('Login failed with status ${response.statusCode}');
      }

      final token = response.data['token'];
      if (token != null) {
        log('🔑 Token received: ${token.substring(0, 10)}...');
      } else {
        log('⚠️ No token received in response');
      }

      log('🎉 Login successful!');
    } on DioException catch (e) {
      log('❌ DioException occurred:');
      log('🔧 Error type: ${e.type}');
      log('📡 Response status: ${e.response?.statusCode}');
      log('📝 Response data: ${e.response?.data}');
      log('📌 Error message: ${e.message}');

      final errorMessage = e.response?.data['message'] ?? 'Login failed';
      log('🚨 Throwing error: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      log('❌ Unexpected error: $e');
      throw Exception('An unexpected error occurred');
    }
  }

  Future<void> signUp({
    required String name, // Changed to name
    required String phone,
    required String password,
    String? fcmToken, // Add fcmToken here too if needed for signup
    String? deviceName, // Add deviceName here too if needed for signup
  }) async {
    // Simulate an API call
    await Future.delayed(const Duration(seconds: 2));
    log(
        'Signing up with: Name: $name, Phone: $phone, Password: $password, FCM Token: $fcmToken, Device Name: $deviceName');
    try {
      final response = await _dio.post(
          '${Constants.baseUrl1}/client/auth/register',
          data: {
            'name': name,
            'phone': phone,
            'password': password,
            'fcm_token': fcmToken, // Pass fcm_token for signup
            'device_name': deviceName, // Pass device_name for signup
          });
      if (response.statusCode == 200) {
        log('Signup successful!');
      } else {
        throw Exception(response.data['message'] ?? 'Signup failed');
      }
    } catch (e) {
      throw Exception('Signup failed: $e');
    }
  }


  Future<UserCredential?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes:[AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,] );
      final oAuthCredential = OAuthProvider("apple.com").credential(
          idToken: appleCredential.identityToken,
          accessToken: appleCredential.authorizationCode
      );
      return await _firebaseAuth.signInWithCredential(oAuthCredential);
    }catch (e){
      print("Error During sign in with Apple: $e");
      return null;
    }
  }


  Future<void> signOut()async{
    await _firebaseAuth.signOut();
  }

}

final authServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return AuthService(dio);
});