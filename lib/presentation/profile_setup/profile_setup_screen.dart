// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:tawsilii/presentation/profile_setup/profile_Notifier.dart';
// import 'package:tawsilii/presentation/resources/color_manager.dart';
// import 'package:tawsilii/presentation/resources/font_manager.dart';
//
// import '../resources/routes_manager.dart';
// import '../resources/strings_manager.dart';
//
//
// class EditProfilePage extends ConsumerStatefulWidget {
//   const EditProfilePage({super.key});
//
//   @override
//   ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
// }
//
// class _EditProfilePageState extends ConsumerState<EditProfilePage> {
//   int? _selectedPaymentMethod;
//   final _firstNameController = TextEditingController();
//   final _lastNameController = TextEditingController();
//
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _addressController = TextEditingController();
//   bool _showAddressField = false;
//
//   @override
//   void dispose() {
//     _firstNameController.dispose();
//     _lastNameController.dispose();
//     _phoneController.dispose();
//     _emailController.dispose();
//     _addressController.dispose();
//     super.dispose();
//   }
//
//   @override
//   void initState() {
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Use the new notifier and state names
//     final profileUpdateState = ref.watch(profileUpdateNotifierProvider);
//     final profileUpdateNotifier = ref.read(profileUpdateNotifierProvider.notifier);
//
//     // Listen to ProfileUpdateState
//     ref.listen<ProfileUpdateState>(profileUpdateNotifierProvider, (previous, current) {
//       if (current.isLoading) {
//         // Optionally show a loading indicator, but usually handled by button state
//       } else if (current.isSuccess) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Profile updated successfully!')),
//         );
//         // Print the response details here
//         print('Profile Update Success:');
//         print('  Status Code: ${current.statusCode}');
//         print('  Status Message: ${current.statusMessage}');
//         print('  Response Data: ${current.responseData}');
//         profileUpdateNotifier.resetState();
//       } else if (current.errorMessage != null) { // HERE: Changed 'error' to 'errorMessage'
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${current.errorMessage}')), // HERE: Changed 'error' to 'errorMessage'
//         );
//         // Error details are already printed in ApiService, but you can add more here if needed
//         print('Profile Update Error: ${current.errorMessage}'); // HERE: Changed 'error' to 'errorMessage'
//         profileUpdateNotifier.resetState();
//       }
//     });
//
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             Navigator.pushNamed(context, Routes.WelcomeRoute);
//           },
//         ),
//         title: Padding(
//           padding: const EdgeInsets.only(top: 8.0),
//           child: const Text(
//             'Edit Profile',
//             style: TextStyle(
//               fontSize: 25,
//               fontWeight: FontWeightManager.semiBold,
//               fontFamily: 'Poppins',
//             ),
//           ),
//         ),
//         centerTitle: false,
//         elevation: 0,
//         foregroundColor: Colors.black,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.only(left: 42.0, right: 43.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Personal Information',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _firstNameController,
//                   keyboardType: TextInputType.name,
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: ColorManager.lightBlueBackground,
//                     hintText: 'first Name',
//                     hintStyle: const TextStyle(fontFamily: 'Poppins'),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide:
//                       BorderSide(color: ColorManager.blue, width: 1.0),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(
//                         vertical: 16.0, horizontal: 16.0),
//                   ),
//                   style: const TextStyle(fontFamily: 'Poppins'),
//                 ),
//
//
//
//                 const SizedBox(height: 16),
//
//
//                 TextFormField(
//                   controller: _lastNameController,
//                   keyboardType: TextInputType.name,
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: ColorManager.lightBlueBackground,
//                     hintText: 'last Name',
//                     hintStyle: const TextStyle(fontFamily: 'Poppins'),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide:
//                       BorderSide(color: ColorManager.blue, width: 1.0),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(
//                         vertical: 16.0, horizontal: 16.0),
//                   ),
//                   style: const TextStyle(fontFamily: 'Poppins'),
//                 ),
//                 const SizedBox(height: 16),
//
//
//                 TextFormField(
//                   controller: _emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: ColorManager.lightBlueBackground,
//                     hintText: AppStrings.email,
//                     hintStyle: const TextStyle(fontFamily: 'Poppins'),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide:
//                       BorderSide(color: ColorManager.blue, width: 1.0),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(
//                         vertical: 16.0, horizontal: 16.0),
//                   ),
//                   style: const TextStyle(fontFamily: 'Poppins'),
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _phoneController,
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: ColorManager.lightBlueBackground,
//                     hintText: AppStrings.phoneNumber,
//                     hintStyle: const TextStyle(fontFamily: 'Poppins'),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide:
//                       BorderSide(color: ColorManager.blue, width: 1.0),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10.0),
//                       borderSide: BorderSide.none,
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(
//                         vertical: 16.0, horizontal: 16.0),
//                   ),
//                   style: const TextStyle(fontFamily: 'Poppins'),
//                 ),
//                 const SizedBox(height: 29),
//                 const Divider(height: 30, thickness: 1, indent: 20, endIndent: 20),
//                 const SizedBox(height: 29),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Address',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         fontFamily: 'Poppins',
//                       ),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.add_circle_outline),
//                       onPressed: () {
//                         setState(() {
//                           _showAddressField = !_showAddressField;
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 if (_showAddressField) ...[
//                   TextFormField(
//                     controller: _addressController,
//                     keyboardType: TextInputType.streetAddress,
//                     decoration: InputDecoration(
//                       filled: true,
//                       fillColor: ColorManager.lightBlueBackground,
//                       hintText: 'Enter your address',
//                       hintStyle: const TextStyle(fontFamily: 'Poppins'),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10.0),
//                         borderSide: BorderSide.none,
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10.0),
//                         borderSide:
//                         BorderSide(color: ColorManager.blue, width: 1.0),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10.0),
//                         borderSide: BorderSide.none,
//                       ),
//                       contentPadding: const EdgeInsets.symmetric(
//                           vertical: 16.0, horizontal: 16.0),
//                     ),
//                     style: const TextStyle(fontFamily: 'Poppins'),
//                   ),
//                   const SizedBox(height: 16),
//                 ] else
//                   const Text(
//                     'Add an address',
//                     style: TextStyle(
//                       color: Colors.grey,
//                       fontFamily: 'Poppins',
//                     ),
//                   ),
//                 const Divider(height: 30, thickness: 1, indent: 20, endIndent: 20),
//                 const SizedBox(height: 32),
//                 const Text(
//                   'Default Payment Method',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     fontFamily: 'Poppins',
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 _buildPaymentMethodOption('Method # 1', 1),
//                 _buildPaymentMethodOption('Method # 2', 2),
//                 _buildPaymentMethodOption('Method # 3', 3),
//                 const SizedBox(height: 40),
//                 Center(
//                   child: SizedBox(
//                     width: 168,
//                     height: 60,
//                     child: ElevatedButton(
//                       onPressed: profileUpdateState.isLoading // Use profileUpdateState here
//                           ? null
//                           : () {
//                         profileUpdateNotifier.updateProfile( // Call the renamed method 'updateProfile'
//                           firstName: _firstNameController.text,
//                           lastName: _lastNameController.text,
//                           email: _emailController.text,
//                           phone: _phoneController.text,
//                           address: _showAddressField && _addressController.text.isNotEmpty ? _addressController.text : null, // Only send address if the field is shown and not empty
//                           defaultPaymentMethod: _selectedPaymentMethod,
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: profileUpdateState.isLoading // Use profileUpdateState here
//                           ? const CircularProgressIndicator(color: Colors.white)
//                           : const Text(
//                         'Save My Info',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontFamily: 'Poppins',
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPaymentMethodOption(String title, int value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontWeight: _selectedPaymentMethod == value
//                   ? FontWeight.bold
//                   : FontWeight.w300,
//               fontSize: 14,
//
//
//               color: _selectedPaymentMethod == value
//                   ? ColorManager.blue
//                   : Colors.black,
//               fontFamily: 'Poppins',
//             ),
//           ),
//           Radio<int>(
//             value: value,
//             groupValue: _selectedPaymentMethod,
//             onChanged: (int? newValue) {
//               setState(() {
//                 _selectedPaymentMethod = newValue;
//               });
//             },
//             activeColor: ColorManager.blue,
//           ),
//         ],
//       ),
//     );
//   }
// }