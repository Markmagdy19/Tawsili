// import 'package:flutter/material.dart';
// import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/private_car.dart';
// import '../../base/Navigation_Bottom/navigation_bottom.dart';
// import '../Subscription_private_car_package/subscription_details.dart';
//
// class SuccessScreen extends StatefulWidget {
//   const SuccessScreen({super.key});
//
//   @override
//   State<SuccessScreen> createState() => _SuccessScreenState();
// }
//
// class _SuccessScreenState extends State<SuccessScreen> {
//   int _selectedIndex = 0;
//
//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Navigator.pop(context),
//         ),
//         backgroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Stack(
//         children: [
//           Center(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.withOpacity(0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Image.asset(
//                       'assets/images/png/right.png',
//                       width: 80,
//                       height: 80,
//                       color: Colors.blue,
//                     ),
//                   ),
//                   const SizedBox(height: 32),
//
//
//                   Text(
//                     'You are successfully subscribed\nTo Private Car Service Plan#1',
//                     textAlign: TextAlign.center,
//                     style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   const SizedBox(height: 48),
//
//                   // Check Ride Summary Button
//                   ElevatedButton(
//                     onPressed: () => _navigateToRideSummary(context),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                           vertical: 16,
//                           horizontal: 32
//                       ),
//                       elevation: 0,
//                     ),
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text('Check Ride Summary'),
//                         SizedBox(width: 8),
//                         Icon(Icons.arrow_forward),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Subscribe To Another Plan Link
//                   TextButton(
//                     onPressed: () => _navigateToSubscriptionPlans(context),
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.add_box_outlined, color: Colors.black54),
//                         SizedBox(width: 8),
//                         Text('Subscribe To Another Plan'),
//                         SizedBox(width: 8),
//                         Icon(Icons.arrow_forward, color: Colors.black54),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           // Bottom Navigation
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: NavigationBottom(
//               selectedIndex: _selectedIndex,
//               onItemTapped: _onItemTapped,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _navigateToRideSummary(BuildContext context) {
//     // Navigation logic for ride summary
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const SubscriptionDetailsScreen()),
//     );
//   }
//
//   void _navigateToSubscriptionPlans(BuildContext context) {
//     // Navigation logic for subscription plans
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const PrivateCarServiceScreen()),
//     );
//   }
// }