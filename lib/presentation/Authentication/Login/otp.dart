// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:pinput/pinput.dart';
//
//
// // otp_controller.dart
//
//
//
// final otpControllerProvider =
// StateNotifierProvider<OtpController, String>((ref) => OtpController());
//
// class OtpController extends StateNotifier<String> {
//   OtpController() : super('');
//
//   void setPhoneNumber(String phone) {
//     state = phone;
//   }
//
//   String get phoneNumber => state;
// }
//
//
//
//
//
// class OTPScreen extends ConsumerStatefulWidget {
//   const OTPScreen({super.key});
//
//   @override
//   ConsumerState<OTPScreen> createState() => _OTPScreenState();
// }
//
// class _OTPScreenState extends ConsumerState<OTPScreen> {
//   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
//   final String validPin = "123456";
//
//   @override
//   Widget build(BuildContext context) {
//     final phoneNumber = ref.watch(otpControllerProvider);
//
//     final defaultPinTheme = PinTheme(
//       width: 56,
//       height: 56,
//       textStyle: const TextStyle(
//         fontSize: 22,
//         color: Colors.black,
//         fontWeight: FontWeight.w600,
//       ),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey.shade300),
//         borderRadius: BorderRadius.circular(12),
//       ),
//     );
//
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 32.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text(
//                 "OTP Verification",
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 "Enter the 6-digit code sent to your number",
//                 style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 phoneNumber,
//                 style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
//               ),
//               const SizedBox(height: 40),
//
//               // OTP input
//               Form(
//                 key: formKey,
//                 child: Column(
//                   children: [
//                     Pinput(
//                       length: 6,
//                       defaultPinTheme: defaultPinTheme,
//                       focusedPinTheme: defaultPinTheme.copyWith(
//                         decoration: defaultPinTheme.decoration!.copyWith(
//                           border: Border.all(color: Theme.of(context).colorScheme.primary),
//                         ),
//                       ),
//                       errorPinTheme: defaultPinTheme.copyWith(
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.red),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       validator: (value) => value == validPin ? null : "Invalid OTP code",
//                       onCompleted: (pin) {
//                         if (formKey.currentState!.validate()) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(content: Text('OTP Verified!')),
//                           );
//                           // Navigate to the next screen here
//                         }
//                       },
//                     ),
//                     const SizedBox(height: 32),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: () {
//                           if (formKey.currentState!.validate()) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(content: Text('OTP Verified!')),
//                             );
//                           }
//                         },
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text('Verify', style: TextStyle(fontSize: 16)),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 40),
//               Text("Didn't receive the code?", style: TextStyle(color: Colors.grey.shade600)),
//               const SizedBox(height: 4),
//               TextButton(
//                 onPressed: () {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('OTP Resent!')),
//                   );
//                 },
//                 child: Text(
//                   'Resend Code',
//                   style: TextStyle(
//                     color: Theme.of(context).colorScheme.primary,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
