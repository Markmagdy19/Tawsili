//
//
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:dio/dio.dart';
//
// // FILE: lib/main.dart
// // This is the entry point of your application.
// void main() async {
//   // 1. Ensure Flutter bindings are initialized. This is required before using plugins.
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // --- TOKEN VALIDATION LOGIC ---
//   // This logic runs while the native splash screen is displayed.
//
//   final ApiService apiService = ApiService();
//   final prefs = await SharedPreferences.getInstance();
//   final String? token = prefs.getString('auth_token');
//
//   // Default to LoginScreen. If token is valid, this will be changed to HomeScreen.
//   Widget initialScreen = const LoginScreen();
//
//   // If a token exists, try to validate it.
//   if (token != null && token.isNotEmpty) {
//     print("Found token. Validating...");
//     final bool isTokenValid = await apiService.validateToken(token);
//     if (isTokenValid) {
//       print("Token is valid. Setting initial screen to Home.");
//       initialScreen = const HomeScreen();
//     } else {
//       print("Token is invalid. Initial screen will be Login.");
//     }
//   } else {
//     print("No token found. Initial screen will be Login.");
//   }
//   // --- END OF LOGIC ---
//
//   // 2. Run the app, passing the determined initial screen.
//   runApp(MyApp(initialScreen: initialScreen));
// }
//
// class MyApp extends StatelessWidget {
//   final Widget initialScreen;
//
//   // The initial screen is passed in from the main function.
//   const MyApp({super.key, required this.initialScreen});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Token Validation',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//       ),
//       // Set the home property to the screen determined in main().
//       home: initialScreen,
//     );
//   }
// }
//
//
// // FILE: lib/api_service.dart
// // This file centralizes all your API-related code.
// class ApiService {
//   // Create a Dio instance with base options
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: 'https://api.yourapi.com/v1', // <-- REPLACE WITH YOUR API BASE URL
//       connectTimeout: const Duration(seconds: 5),
//       receiveTimeout: const Duration(seconds: 3),
//     ),
//   );
//
//
//   Future<bool> validateToken(String token) async {
//     try {
//       // Make the API call. We add the token to the header.
//       final response = await _dio.get(
//         '/auth/validate-token', // <-- REPLACE WITH YOUR VALIDATION ENDPOINT
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//           },
//         ),
//       );
//
//       // Your API should return a 2xx status code for a valid token.
//       // Dio considers status codes in the 200-299 range as successful.
//       // If the server returns 401, Dio will throw a DioException, which is caught below.
//       if (response.statusCode == 200) {
//         print("Token is valid.");
//         return true;
//       } else {
//         // Handle other potential success codes if your API uses them.
//         print("Token is invalid with status code: ${response.statusCode}");
//         return false;
//       }
//     } on DioException catch (e) {
//       // This block catches network errors and non-2xx status codes.
//       // A 401 Unauthorized error from your server will land here.
//       if (e.response != null) {
//         // The server responded with an error code (4xx, 5xx)
//         print("Error validating token: ${e.response?.statusCode} - ${e.response?.data}");
//       } else {
//         // Error occurred while setting up or sending the request
//         print("Network error validating token: ${e.message}");
//       }
//       return false;
//     } catch (e) {
//       // Catch any other unexpected errors
//       print("An unexpected error occurred: $e");
//       return false;
//     }
//   }
// }
//
//
//
