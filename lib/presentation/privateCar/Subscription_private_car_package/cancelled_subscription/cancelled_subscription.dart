// import 'package:flutter/material.dart';
// import 'package:tawsilii/presentation/privateCar/Subscription_private_car_package/subscription_screen.dart';
// import '../../../complaint/curves&edges.dart';
// import '../../../resources/color_manager.dart';
// import 'cancelled_subscription_details.dart';
//
//
//
// class CancelledSubscriptionScreen extends StatefulWidget {
//   const CancelledSubscriptionScreen({super.key});
//
//   @override
//   State<CancelledSubscriptionScreen> createState() => _CancelledSubscriptionScreenState();
// }
//
// class _CancelledSubscriptionScreenState extends State<CancelledSubscriptionScreen> {
//   int _selectedIndex = 1; // Default to 'Cancelled' tab as in scrn.png
//
//   void _onTabTapped(int index) {
//     if (_selectedIndex == index) {
//       return; // Do nothing if the same tab is tapped
//     }
//
//     setState(() {
//       _selectedIndex = index;
//     });
//
//     if (index == 0) {
//       // If "Active Subscriptions" is selected, navigate to SubscriptionScreen
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const SubscriptionScreen()),
//       );
//     }
//     // No explicit navigation needed for index 1 (Cancelled) as we are already on this screen
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFE6F0FF),
//       body: Column(
//         children: [
//           HeaderSection(
//             selectedIndex: _selectedIndex,
//             onTabTapped: _onTabTapped, // Use the new _onTabTapped method
//           ),
//           Expanded(
//             child: Container(
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//               ),
//               padding: const EdgeInsets.all(20),
//               // Wrap the Column with SingleChildScrollView to make it scrollable
//               child: SingleChildScrollView( // <--- Added SingleChildScrollView here
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         // Car icon
//                         Image.asset(
//                           'assets/images/png/car2.png', // Placeholder, ensure you have this asset
//                           width: 30,
//                           height: 30,
//                           color: Colors.black,
//                         ),
//                         const SizedBox(width: 8),
//                         // Conditional text based on selected tab
//                         Text(
//                           _selectedIndex == 0
//                               ? "Here you can view\nYour subscription details & Manage your Rides."
//                               : "Here you can view\nYour canceled subscriptions details.",
//                           style: const TextStyle(fontWeight: FontWeight.w500),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),
//                     // Render tiles based on selected tab
//                     if (_selectedIndex == 0) ...[
//                       // Active Subscriptions - These won't be visible on this screen after navigation
//                       // But if you were to stay on this screen and just change content, this would be relevant.
//                       // For direct navigation, this section will effectively not be reached on this screen.
//                       SubscriptionTile(
//                         title: "Private Car Plan # 1",
//                         id: "12KH769U",
//                         isCancelled: false,
//                       ),
//                       SubscriptionTile(
//                         title: "Private Car Plan # 2",
//                         id: "04BK0768U",
//                         isCancelled: false,
//                       ),
//                     ] else ...[
//                       // Cancelled Subscriptions
//                       // Using a List.generate to avoid repetition and make it easier to add/remove
//                       // If you have a dynamic list from an API, you'd map that list to SubscriptionTile widgets.
//                       ...List.generate(7, (index) =>
//                           SubscriptionTile(
//                             title: "Private Car Plan # ${index + 1}",
//                             id: "04BK0768U",
//                             isCancelled: true,
//                           )
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class HeaderSection extends StatelessWidget {
//   final int selectedIndex;
//   final ValueChanged<int> onTabTapped;
//
//   const HeaderSection({
//     super.key,
//     required this.selectedIndex,
//     required this.onTabTapped,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final double screenWidth = MediaQuery.of(context).size.width;
//     const double headerHeight = 190.0;
//     const double tabBarHeight = 63.0;
//     const double outerBorderRadius = 70.5;
//     const double selectedTabWidth = 210.0;
//
//     return SizedBox(
//       height: headerHeight,
//       child: Stack(
//         children: [
//           // Background gradient
//           Container(
//             padding: const EdgeInsets.fromLTRB(16, 50, 16, 20),
//             width: double.infinity,
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFFEEF6FF), Color(0xFF1877F2)],
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.arrow_back, color: Colors.black),
//                       onPressed: () {
//                         Navigator.pop(context);
//                       },
//                     ),
//                     const SizedBox(width: 10),
//                     Text(
//                       'Private Car Service',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         fontSize: 25,
//                         color: ColorManager.darkGray,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           Positioned(
//             left: 0,
//             right: 0,
//             bottom: -13,
//             child: Container(
//               height: tabBarHeight,
//               width: screenWidth,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(outerBorderRadius)),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   // Active Subscriptions Tab
//                   if (selectedIndex == 0)
//                     SizedBox(
//                       width: selectedTabWidth,
//                       child: _buildTab(
//                         isSelected: true,
//                         onTap: () => onTabTapped(0),
//                         iconPath: 'assets/images/png/recycle.png',
//                         label: 'Active ',
//                         boldLabel: 'Subscriptions',
//                       ),
//                     )
//                   else
//                     Expanded(
//                       child: _buildTab(
//                         isSelected: false,
//                         onTap: () => onTabTapped(0),
//                         iconPath: 'assets/images/png/recycle.png',
//                         label: 'Active ',
//                         boldLabel: 'Subscriptions',
//                       ),
//                     ),
//                   const SizedBox(width: 0),
//                   // Cancelled Tab
//                   if (selectedIndex == 1)
//                     SizedBox(
//                       width: selectedTabWidth,
//                       child: _buildTab(
//                         isSelected: true,
//                         onTap: () => onTabTapped(1),
//                         iconPath: 'assets/images/png/cancelled.png',
//                         label: ' ',
//                         boldLabel: 'Cancelled',
//                       ),
//                     )
//                   else
//                     Expanded(
//                       child: _buildTab(
//                         isSelected: false,
//                         onTap: () => onTabTapped(1),
//                         iconPath: 'assets/images/png/cancelled.png',
//                         label: ' ',
//                         boldLabel: 'Cancelled',
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTab({
//     required bool isSelected,
//     required VoidCallback onTap,
//     required String iconPath,
//     required String label,
//     required String boldLabel,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: CustomPaint(
//         painter: isSelected ? TCustomIndicatorPainter() : TSelectedCategoryPainter(isCategorySelected: isSelected),
//         child: Container(
//           height: 63,
//           child: isSelected // Apply padding differently based on selection
//               ? Padding(
//             padding: const EdgeInsets.only(left: 41.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(right: 2.0),
//                   child: Image.asset(iconPath, color: isSelected ? ColorManager.red : Colors.black, width: 40, height: 40),
//                 ),
//                 Expanded(
//                   child: Text.rich(
//                     TextSpan(
//                       children: [
//                         TextSpan(text: label, style: TextStyle(fontSize: 16, color: isSelected ? ColorManager.red : Colors.black)),
//                         TextSpan(text: boldLabel, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.red : Colors.black)),
//                       ],
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//           )
//               : Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: const EdgeInsets.only(left: 0.0),
//                 child: Image.asset(iconPath, color: isSelected ? ColorManager.blue : Colors.black, width: 40, height: 40),
//               ),
//               const SizedBox(width: 4),
//               Text.rich(
//                 TextSpan(
//                   children: [
//                     TextSpan(text: label, style: TextStyle(fontSize: 14, color: isSelected ? ColorManager.blue : Colors.black)),
//                     TextSpan(text: boldLabel, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.blue : Colors.black)),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class SubscriptionTile extends StatefulWidget {
//   final String title;
//   final String id;
//   final bool isCancelled; // This still dictates the initial appearance for cancelled items
//
//   const SubscriptionTile({
//     super.key,
//     required this.title,
//     required this.id,
//     this.isCancelled = false,
//   });
//
//   @override
//   State<SubscriptionTile> createState() => _SubscriptionTileState();
// }
//
// class _SubscriptionTileState extends State<SubscriptionTile> {
//   bool _isTapped = false; // Internal state to track if this tile is currently being tapped
//
//   @override
//   Widget build(BuildContext context) {
//     Color backgroundColor;
//     Color textColor;
//     Color iconColor;
//
//     if (_isTapped) {
//       backgroundColor = ColorManager.redNotification; // Light red for tapped
//       textColor = Colors.red;
//       iconColor = Colors.red;
//     } else if (widget.isCancelled) {
//       backgroundColor =ColorManager.white; // Original light red for cancelled
//       textColor = Colors.red;
//       iconColor = Colors.red;
//     } else {
//       backgroundColor = Colors.white; // Default white for non-cancelled, non-tapped
//       textColor = Colors.black;
//       iconColor = Colors.black;
//     }
//
//
//
//     return GestureDetector(
//       onTapDown: (_) { // When the user taps down, set _isTapped to true
//         setState(() {
//           _isTapped = true;
//         });
//       },
//       onTapUp: (_) { // When the user lifts their finger, set _isTapped to false
//         setState(() {
//           _isTapped = false;
//         });
//         // Now navigate after the visual feedback
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => const CancelledSubscriptionDetailsScreen(),
//           ),
//         );
//       },
//       onTapCancel: () { // If the tap is cancelled (e.g., user drags finger away)
//         setState(() {
//           _isTapped = false;
//         });
//       },
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 10),
//         decoration: BoxDecoration(
//           color: backgroundColor,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: ListTile(
//           title: Text(
//             widget.title,
//             style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
//           ),
//           subtitle: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text("Subscription ID Number"),
//               Text(
//                 widget.id,
//                 style: TextStyle(color: ColorManager.darkGray, fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//           trailing: Icon(Icons.chevron_right, color: ColorManager.darkGray),
//           isThreeLine: true,
//           contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
//           // onTap is now handled by GestureDetector's onTapUp
//         ),
//       ),
//     );
//   }
// }