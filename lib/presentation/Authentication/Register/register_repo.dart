// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../app/constants.dart';
// import '../../../domain/models/Register_request_model/register_request.dart';
//
// class AuthRepository {
//   final Dio dio;
//
//   AuthRepository(this.dio);
//
//   Future<Map<String, dynamic>> sendOtp(String phone) async {
//     final response = await dio.post('${Constants.baseUrl}/v1/auth/client/register_otp', data: {"phone": phone});
//     return response.data;
//   }
//
//
//
//   Future<Map<String, dynamic>> registerUser(RegisterRequest user) async {
//     final response = await dio.post('${Constants.baseUrl}/v1/auth/client/register', data: user.toJson());
//
//     if (response.statusCode == 200) {
//       print("Status: ${response.data['status']}");
//       print("Message: ${response.data['message']}");
//       return response.data;
//     } else {
//       throw Exception('Failed to register user');
//     }
//   }
// }
//
// final dioProvider = Provider<Dio>((ref) {
//   final dio = Dio(BaseOptions(
//     headers: {'Content-Type': 'application/json'},
//   ));
//   return dio;
// });
//
//
//
//
//
//
// final authRepositoryProvider = Provider<AuthRepository>((ref) {
//   final dio = ref.watch(dioProvider);
//   return AuthRepository(dio);
// });
//
//
