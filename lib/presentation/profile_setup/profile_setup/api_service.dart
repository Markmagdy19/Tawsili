// // api_service.dart
// import 'package:dio/dio.dart';
// import 'dart:io'; // Import dart:io for File
// import '../../../app/constants.dart';
//
// class ApiService {
//   final Dio _dio;
//
//   ApiService(this._dio);
//
//   Future<Response> updateProfile({
//     required String fullName,
//     required String email,
//     required String phone,
//     String? address,
//     int? defaultPaymentMethod,
//     File? profilePicture, // Add profilePicture parameter
//   }) async {
//     try {
//       FormData formData = FormData.fromMap({
//         'fullName': fullName,
//         'email': email,
//         'phone': phone,
//         if (address != null && address.isNotEmpty) 'address': address,
//         if (defaultPaymentMethod != null) 'defaultPaymentMethod': defaultPaymentMethod,
//         if (profilePicture != null)
//           'profilePicture': await MultipartFile.fromFile(
//             profilePicture.path,
//             filename: profilePicture.path.split('/').last,
//           ),
//       });
//
//       final response = await _dio.post(
//         '${Constants.baseUrl1}/client/edit-profile',
//         data: formData, // Send formData
//       );
//       return response;
//     } on DioException catch (e) {
//       print('Dio error: $e');
//       print('Response data: ${e.response?.data}');
//       throw Exception('Failed to update profile: ${e.message}');
//     } catch (e) {
//       print('General error: $e');
//       throw Exception('An unexpected error occurred: $e');
//     }
//   }
// }