import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../app/constants.dart';

final dioProvider = Provider((ref) => Dio());

class AuthService {
  final Dio _dio;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AuthService(this._dio);

  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'aborted-by-user',
          message: 'Sign in was cancelled by the user',
        );
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw FirebaseAuthException(
        code: 'google-sign-in-failed',
        message: e.toString(),
      );
    }
  }

  FirebaseAuthException _handleFirebaseAuthException(FirebaseAuthException e) {
    return e;
  }

  Future<void> login(String phoneNumber, String password) async {
    try {
      print('⏳ Attempting login with phone: $phoneNumber');

      final url = '${Constants.baseUrl}/v1/auth/client/login';
      print('🌐 Sending request to: $url');
      print(
        '📦 Request payload: {phone_number: $phoneNumber, password: ******}',
      );

      final response = await _dio.post(
        url,
        data: {'phone_number': phoneNumber, 'password': password},
      );

      print('✅ Response received - Status Code: ${response.statusCode}');
      print('📦 Response data: ${response.data}');

      if (response.statusCode != 200) {
        print('❌ Login failed - Status code: ${response.statusCode}');
        print('🔍 Response data: ${response.data}');
        throw Exception('Login failed with status ${response.statusCode}');
      }

      final token = response.data['token'];
      if (token != null) {
        print('🔑 Token received: ${token.substring(0, 10)}...');
      } else {
        print('⚠️ No token received in response');
      }

      print('🎉 Login successful!');
    } on DioException catch (e) {
      print('❌ DioException occurred:');
      print('🔧 Error type: ${e.type}');
      print('📡 Response status: ${e.response?.statusCode}');
      print('📝 Response data: ${e.response?.data}');
      print('📌 Error message: ${e.message}');

      final errorMessage = e.response?.data['message'] ?? 'Login failed';
      print('🚨 Throwing error: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('An unexpected error occurred');
    }
  }


  Future<void> signUp({
    required String name,
    required String phone,
    required String password,
  }) async {
    // Simulate an API call
    await Future.delayed(const Duration(seconds: 2));
    print('Signing up with: Name: $name, Email/Phone: $phone, Password: $password');
    try {
      final response = await _dio.post( '${Constants.baseUrl}/v1/auth/client/register',
         data: {
        'name': name,
        'Phone': phone,
        'password': password,
      });
      if (response.statusCode == 200) {
        // Handle successful signup (e.g., store token, navigate)
        print('Signup successful!');
      } else {
        throw Exception(response.data['message'] ?? 'Signup failed');
      }
    } catch (e) {
      throw Exception('Signup failed: $e');
    }
  }
}



class SignUpController {
  final dioProvider = Provider((ref) => Dio());
  final Dio dio;

  SignUpController(this.dio);

  Future<void> signUp({
    required String name,
    required String phone,
    required String password,
  }) async {
    // Simulate an API call
    await Future.delayed(const Duration(seconds: 2));
    print('Signing up with: Name: $name, Email/Phone: $phone, Password: $password');
    try {
      final response = await dio.post( '${Constants.baseUrl}/v1/auth/client/register',
          data: {
            'name': name,
            'Phone': phone,
            'password': password,
          });
      if (response.statusCode == 200) {
        // Handle successful signup (e.g., store token, navigate)
        print('Signup successful!');
      } else {
        throw Exception(response.data['message'] ?? 'Signup failed');
      }
    } catch (e) {
      throw Exception('Signup failed: $e');
    }
  }


}
final authServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return AuthService(dio);
});
