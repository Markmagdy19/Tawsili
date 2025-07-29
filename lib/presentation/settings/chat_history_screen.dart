// import 'package:flutter/material.dart';
// import 'package:tawsilii/presentation/complaint/curves&edges.dart';
// import '../complaint/complaint_forms_support_history.dart';
// import '../privateCar/Subscription_private_car_package/cancelled_subscription/cancelled_subscription_details.dart';
// import '../resources/color_manager.dart';
//
//
//
// class ChatHistoryScreen extends StatefulWidget {
//   const ChatHistoryScreen({super.key});
//
//   @override
//   State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
// }
//
// class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
//   int _selectedIndex = 0; // Default to 'Cancelled' tab as in scrn.png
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
//     if (index == 1) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const ComplaintFormSupportScreenHistory()),
//       );
//     }
//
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
//                     const SizedBox(height: 30),
//
//                     // Render tiles based on selected tab
//                     if (_selectedIndex == 1) ...[
//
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
//     const double selectedTabWidth = 200.0;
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
//                       'Support History',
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
//           Positioned(left: -3, // Adjusted to align correctly with the design (from complaint.dart)
//             right: 0,
//             bottom: -13,
//
//
//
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
//                   if (selectedIndex == 1)
//                     SizedBox(
//                       width: selectedTabWidth,
//                       child: _buildTab(
//                         isSelected: true,
//                         onTap: () => onTabTapped(1),
//                         iconPath: 'assets/images/png/file-dislike.png',
//                         label: 'Complaint ',
//                         boldLabel: 'Forms',
//                       ),
//                     )
//                   else
//                     Expanded(
//                       child: _buildTab(
//                         isSelected: false,
//                         onTap: () => onTabTapped(1),
//                         iconPath: 'assets/images/png/file-dislike.png',
//                         label: 'Complaint ',
//                         boldLabel: 'Forms',
//                       ),
//                     ),
//                   const SizedBox(width: 0),
//                   // Cancelled Tab
//                   if (selectedIndex == 0)
//                     SizedBox(
//                       width: selectedTabWidth,
//                       child: _buildTab(
//                         isSelected: true,
//                         onTap: () => onTabTapped(0),
//                         iconPath: 'assets/images/png/brand-hipchat.png',
//                         label: ' ',
//                         boldLabel: 'Chat',
//                       ),
//                     )
//                   else
//                     Expanded(
//                       child: _buildTab(
//                         isSelected: false,
//                         onTap: () => onTabTapped(0),
//                         iconPath: 'assets/images/png/brand-hipchat.png',
//                         label: ' ',
//                         boldLabel: 'Chat',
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
//                   child: Image.asset(iconPath, color: isSelected ? ColorManager.blue : Colors.black, width: 40, height: 40),
//                 ),
//                 Expanded(
//                   child: Text.rich(
//                     TextSpan(
//                       children: [
//                         TextSpan(text: label, style: TextStyle(fontSize: 16, color: isSelected ? ColorManager.blue: Colors.black)),
//                         TextSpan(text: boldLabel, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.blue : Colors.black)),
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
//       backgroundColor = ColorManager.lightBlueBackground; // Light red for tapped
//       textColor = Colors.black;
//       iconColor = Colors.white;
//     } else if (widget.isCancelled) {
//       backgroundColor =ColorManager.lightBlueBackground; // Original light red for cancelled
//       textColor = Colors.black;
//       iconColor = Colors.white;
//     } else {
//       backgroundColor =  ColorManager.lightBlueBackground;
//       textColor = Colors.black;
//       iconColor = Colors.white;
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