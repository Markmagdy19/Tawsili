// // api_service.dart
// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:pretty_dio_logger/pretty_dio_logger.dart';
// import 'dart:io'; // Import for File
// import '../../../app/constants.dart';
// import '../../../domain/models/user.dart';
// import '../../Authentication/Login/auth_service-login.dart';
//
// class UserApiService {
//   final Dio _dio;
//   final AuthService _authService;
//
//   UserApiService(this._dio, this._authService);
//
//   Future<User> fetchUserProfile() async {
//     try {
//       final user = await _authService.getUserProfileFromLocal();
//       if (user == null) {
//         throw Exception('User profile not found locally. Please log in again.');
//       }
//       return user;
//     } catch (e) {
//       print('Error retrieving user profile from local storage: $e');
//       throw Exception('Failed to load user profile: $e');
//     }
//   }
//
//   Future<User> completeProfile({
//     File? profilePicture,
//     required bool enableNotifications,
//     required String preferredLanguage,
//   }) async {
//     try {
//       final String? token = await _authService.getToken(); // Assuming you have a method to get the token
//       if (token == null) {
//         throw Exception('Authentication token not found. Please log in again.');
//       }
//
//       FormData formData = FormData.fromMap({
//         'enable_notifications': enableNotifications ? 1 : 0,
//         'preferred_language': preferredLanguage,
//       });
//
//       if (profilePicture != null) {
//         formData.files.add(MapEntry(
//           'profile_picture',
//           await MultipartFile.fromFile(profilePicture.path, filename: profilePicture.path.split('/').last),
//         ));
//       }
//
//       final response = await _dio.post(
//         '${Constants.baseUrl1}/client/complete-profile',
//         data: formData,
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Content-Type': 'multipart/form-data',
//           },
//         ),
//       );
//
//       if (response.statusCode == 200) {
//         // Assuming your API returns the updated user object
//         return User.fromJson(response.data);
//       } else {
//         throw Exception('Failed to complete profile: ${response.statusCode} ${response.statusMessage}');
//       }
//     } catch (e) {
//       print('Error completing profile: $e');
//       throw Exception('Failed to complete profile: $e');
//     }
//   }
// }
//
// final dioProvider = Provider<Dio>((ref) {
//   final dio = Dio(BaseOptions(
//     connectTimeout: const Duration(seconds: 10),
//     receiveTimeout: const Duration(seconds: 10),
//     headers: {
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//     },
//   ));
//
//   dio.interceptors.add(
//     PrettyDioLogger(
//       requestHeader: true,
//       requestBody: true,
//       responseBody: true,
//       responseHeader: false,
//       error: true,
//       compact: false,
//     ),
//   );
//
//   return dio;
// });
//
// final userApiServiceProvider = Provider<UserApiService>((ref) {
//   final dio = ref.read(dioProvider);
//   final authService = ref.read(authServiceProvider);
//   return UserApiService(dio, authService);
// });
//
// final userProfileProvider = FutureProvider<User>((ref) async {
//   final userApiService = ref.read(userApiServiceProvider);
//   return userApiService.fetchUserProfile();
// });