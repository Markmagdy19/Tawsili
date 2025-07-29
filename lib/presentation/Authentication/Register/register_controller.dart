// // register_controller.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:tawsilii/presentation/Authentication/Register/register_repo.dart';
// import '../../../domain/models/Register_request_model/register_request.dart';
// import '../../resources/routes_manager.dart';
// import '../Login/otp.dart';
//
// final registerControllerProvider =
// StateNotifierProvider<RegisterController, AsyncValue<Map<String, dynamic>>>(
//       (ref) => RegisterController(ref),
// );
//
// class RegisterController extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
//   final Ref ref;
//   final AuthRepository _repo;
//
//   String phoneNumber = '';
//   String name = '';
//   String email = '';
//   String password = '';
//   String confirmPassword = '';
//
//   RegisterController(this.ref)
//       : _repo = ref.read(authRepositoryProvider),
//         super(const AsyncValue.data({}));
//
//   // Setters
//   void updatePhoneNumber(String value) => phoneNumber = value;
//   void updateName(String value) => name = value;
//   void updateEmail(String value) => email = value;
//   void updatePassword(String value) => password = value;
//   void updateConfirmPassword(String value) => confirmPassword = value;
//
//   Future<void> registerUser(RegisterRequest user) async {
//     state = const AsyncValue.loading();
//     try {
//       final response = await _repo.registerUser(user);
//       state = AsyncValue.data(response);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }
//
//   Future<void> sendOtp(BuildContext context) async {
//     // Field validations
//     if (phoneNumber.isEmpty) {
//       state = AsyncValue.error("Please enter your phone number", StackTrace.current);
//       return;
//     }
//     if (name.isEmpty) {
//       state = AsyncValue.error("Please enter your name", StackTrace.current);
//       return;
//     }
//     if (email.isEmpty) {
//       state = AsyncValue.error("Please enter your email", StackTrace.current);
//       return;
//     }
//     if (password.isEmpty || confirmPassword.isEmpty) {
//       state = AsyncValue.error("Please enter and confirm your password", StackTrace.current);
//       return;
//     }
//     if (password != confirmPassword) {
//       state = AsyncValue.error("Passwords do not match", StackTrace.current);
//       return;
//     }
//
//     state = const AsyncValue.loading();
//
//     try {
//       final response = await _repo.sendOtp(phoneNumber);
//       state = AsyncValue.data(response);
//
//       // ✅ Store phone number in the OTP controller
//       ref.read(otpControllerProvider.notifier).setPhoneNumber(phoneNumber);
//
//       // ✅ Navigate to OTP screen
//       Navigator.pushNamed(context, Routes.OTP);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }
// }
