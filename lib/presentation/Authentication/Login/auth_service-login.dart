// auth_service-login.dart
import 'dart:io';
import 'dart:developer';
import 'dart:convert';
import 'dart:async'; // Import the dart:async library for TimeoutException
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as FBAuth;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawsilii/presentation/Home/Api_service.dart';
import '../../../app/constants.dart';
import '../../../app/utils.dart';
import '../../Home/Home_screen.dart';
import '../../profile_setup/welcome_profile/welcome_profile_screen.dart';
import '../../../domain/models/user.dart'; // Ensure this import path is correct

class APIs {
  static FBAuth.FirebaseAuth auth = FBAuth.FirebaseAuth.instance;
  static final Dio _dio = Dio(BaseOptions(
    followRedirects: true,
    maxRedirects: 5,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  Stream<FBAuth.User?> authStateChanges() => auth.authStateChanges();
  String getUserEmail() => auth.currentUser?.email ?? "User";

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
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  },
)));

class AuthService {
  final Dio _dio;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FBAuth.FirebaseAuth _firebaseAuth = FBAuth.FirebaseAuth.instance;
  static const String _tokenKey = 'client_token';
  static const String _userProfileKey = 'user_profile';

  AuthService(this._dio) {
    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: false,
      ),
    );
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    log('Token saved to SharedPreferences: $token');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Future<void> saveUserProfile(User user) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setString(_userProfileKey, jsonEncode(user.toJson()));
  //   log('User profile saved to SharedPreferences: ${user.toJson()}');
  // }

  Future<User?> getUserProfileFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final userJsonString = prefs.getString(_userProfileKey);
    if (userJsonString != null) {
      return User.fromJson(jsonDecode(userJsonString));
    }
    return null;
  }

  Future<void> deleteTokenAndProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userProfileKey);
    log('Token and User Profile deleted from SharedPreferences');
  }

  Future<bool> validateTokenApi() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      log('validateTokenApi: No token found. Returning false.');
      return false;
    }

    try {
      log('validateTokenApi: Attempting to validate token with backend...');
      final url = '${Constants.baseUrl1}/client/auth/validate-token';
      final response = await _dio.post(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      ).timeout(const Duration(seconds: 15));

      log('validateTokenApi: Response status code: ${response.statusCode}');
      if (response.statusCode == 200) {
        log('validateTokenApi: Token is valid. Returning true.');
        return true;
      } else {
        log('validateTokenApi: Token validation failed. Unexpected status code: ${response.statusCode}. Returning false.');
        return false;
      }
    } on TimeoutException {
      log('validateTokenApi: Request timed out. Returning false.');
      return false;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        log('validateTokenApi: Token invalid or expired (401/403). Deleting token and returning false.');
        await deleteTokenAndProfile();
      } else {
        log('validateTokenApi: DioException occurred. Message: ${e.message}. Status code: ${e.response?.statusCode}. Returning false.');
      }
      return false;
    } catch (e) {
      log('validateTokenApi: An unexpected error occurred. Error: $e. Returning false.');
      return false;
    }
  }


  Future<void> handleGoogleBtnClick(BuildContext context) async {
    Dialogs.showProgressBar(context);
    try {
      final FBAuth.UserCredential? userCredential = await _signInWithGoogle(context);
      Navigator.pop(context);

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

  Future<FBAuth.UserCredential?> _signInWithGoogle(BuildContext context) async {
    try {
      final result = await InternetAddress.lookup('example.com');
      if (result.isEmpty || result[0].rawAddress.isEmpty) {
        throw const SocketException('No internet connection');
      }

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FBAuth.FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Sign in aborted by user',
        );
      }

      final GoogleSignInAuthentication googleAuth = await googleUser
          .authentication;
      final credential = FBAuth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } catch (e) {
      log('_signInWithGoogle error: $e');
      if (context.mounted) {
        String errorMessage = 'Something Went Wrong (Check Internet!)';
        if (e is SocketException) {
          errorMessage = 'No internet connection';
        } else if (e is FBAuth.FirebaseAuthException) {
          errorMessage = e.message ?? 'Firebase Auth error';
        }
        Dialogs.showSnackbar(context, errorMessage);
      }
      return null;
    }
  }

// In auth_service-login.dart

  Future<User> fetchUserFromApi(String token) async {
    try {
      final url = '${Constants.baseUrl1}/client/get-profile';
      final response = await _dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {

        final responseData = response.data['data'] as Map<String, dynamic>;

        final userData = responseData['user'] as Map<String, dynamic>;

        final subscriptionsData = responseData['subscriptions'] as Map<String, dynamic>;

        userData['subscriptions'] = subscriptionsData;

        // 5. Pass the newly combined map to the fromJson factory.
        return User.fromJson(userData);

        // ** FIX ENDS HERE **

      } else {
        throw Exception('Failed to fetch user data');
      }
    } on DioException catch (e) {
      throw Exception('Error fetching user data: ${e.message}');
    }
  }


  Future<User> login(String phoneNumber, String password, {String? fcmToken, String? deviceName}) async {
    try {
      log('⏳ Attempting login with phone: $phoneNumber');
      final url = '${Constants.baseUrl1}/client/auth/login';

      final response = await _dio.post(
        url,
        data: {
          'phone': phoneNumber,
          'password': password,
          'fcm_token': fcmToken,
          'device_name': deviceName,
        },
      );

      if (response.statusCode == 200) {
        final dynamic responseData = response.data;
        if (responseData is! Map<String, dynamic>) {
          log('❌ Invalid server response: Expected a JSON object, but received ${responseData.runtimeType}.');
          throw Exception('Login failed: Invalid server response.');
        }

        final loginResponse = LoginResponse.fromJson(responseData);

        if (loginResponse.status) {
          final token = loginResponse.data.user.token;
          if (token != null && token.isNotEmpty) {
            await saveToken(token);
            log('🔑 Token received and saved: ${token.substring(0, 10)}...');

            // **CRITICAL CHANGE:**
            // Check for a null return from fetchUserFromApi before proceeding.
            final User user = await fetchUserFromApi(token); // FIX: Removed the nullable '?' from User, as the function throws if null.
            if (user == null) {
              log('❌ Failed to fetch user profile from API.');
              throw Exception('Login failed: Unable to retrieve user profile.');
            }

            log('🎉 Login successful! User profile fetched and saved.');
            // Ensure you are calling saveUserProfile with the non-null user object.
            // await saveUserProfile(user);

            return user;
          } else {
            log('⚠️ No token received in response or token is empty');
            throw Exception('Token not found in login response');
          }
        } else {
          log('❌ Login API returned status false: ${loginResponse.message}');
          throw Exception(loginResponse.message);
        }
      } else {
        log('❌ Login failed - Status code: ${response.statusCode}');
        throw Exception('Login failed with status ${response.statusCode}');
      }
    } on DioException catch (e) {
      final errorMessage = e.response?.data['message'] ?? 'Login failed';
      log('🚨 Throwing error: $errorMessage');
      throw Exception(errorMessage);
    } catch (e) {
      log('❌ Unexpected error: $e');
      throw Exception('An unexpected error occurred');
    }
  }


  Future<void> signUp({
    required String name,
    required String phone,
    required String password,
    String? fcmToken,
    String? deviceName,
  }) async {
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
            'fcm_token': fcmToken,
            'device_name': deviceName,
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

  Future<FBAuth.UserCredential?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes:[AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,] );
      final oAuthCredential = FBAuth.OAuthProvider("apple.com").credential(
          idToken: appleCredential.identityToken,
          accessToken: appleCredential.authorizationCode
      );
      return await _firebaseAuth.signInWithCredential(oAuthCredential);
    }catch (e){
      print("Error During sign in with Apple: $e");
      return null;
    }
  }

  Future<void> logoutBackend() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        log('No token found for logout.');
        return;
      }

      final response = await _dio.post(
        '${Constants.baseUrl1}/client/auth/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        log('Successfully logged out from backend.');
      } else {
        log('Backend logout failed with status: ${response.statusCode}. Data: ${response.data}');
      }
    } on DioException catch (e) {
      log('Error during backend logout: ${e.message}');
    } catch (e) {
      log('An unexpected error occurred during backend logout: $e');
    }
  }

  Future<void> signOut(WidgetRef ref)async{
    await _firebaseAuth.signOut();
    await deleteTokenAndProfile();
    await logoutBackend();
    ref.invalidate(userProfileProvider);

  }
}

final authServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return AuthService(dio);
});

// ADD THIS NEW PROVIDER
final userProfileProvider = FutureProvider<User>((ref) async {
  final authService = ref.watch(authServiceProvider);
  // First, get the token from storage
  final token = await authService.getToken();

  // If there's no token, the user is not logged in.
  if (token == null || token.isEmpty) {
    // You can either throw an error or return a default/empty user
    throw Exception('User is not authenticated.');
  }

  // Fetch the user profile from the API using the token
  return authService.fetchUserFromApi(token);
});