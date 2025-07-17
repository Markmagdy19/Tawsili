/*

the Api is not ready as the status of the subscription is not available in the response.,and the Cancellation Date


*/










// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:tawsilii/presentation/resources/color_manager.dart';
// import 'package:intl/intl.dart';
// import '../../School_bus/school-bus-tracking.dart';
// import 'api_service.dart';
// import 'models.dart'; // Import the models file
//
// class UniBusSubscriptionDetailsScreen extends StatefulWidget {
//   const UniBusSubscriptionDetailsScreen({super.key});
//
//   @override
//   State<UniBusSubscriptionDetailsScreen> createState() =>
//       _UniBusSubscriptionDetailsScreenState();
// }
//
// class _UniBusSubscriptionDetailsScreenState
//     extends State<UniBusSubscriptionDetailsScreen> {
//   // Corrected type from UniSubscription to Subscription
//   Future<UniSubscription>? _subscriptionFuture;
//   final FetchUniBusApiServiceDetails _apiService =
//   FetchUniBusApiServiceDetails();
//
//   @override
//   void initState() {
//     super.initState();
//     _subscriptionFuture = _apiService.fetchSubscriptionDetails();
//   }
//
//   // Helper function to format date strings
//   String _formatDate(String dateTimeString) {
//     try {
//       DateTime dateTime = DateTime.parse(dateTimeString);
//       return DateFormat(
//         'd\'${_getDaySuffix(dateTime.day)}\' MMMM, yyyy',
//       ).format(dateTime);
//     } catch (e) {
//       return dateTimeString;
//     }
//   }
//
//   String _getDaySuffix(int day) {
//     if (day >= 11 && day <= 13) {
//       return 'th';
//     }
//     switch (day % 10) {
//       case 1:
//         return 'st';
//       case 2:
//         return 'nd';
//       case 3:
//         return 'rd';
//       default:
//         return 'th';
//     }
//   }
//
//   // Helper function to format time strings
//   String _formatTime(String timeString) {
//     try {
//       // Assuming timeString is in "HH:mm:ss" format
//       final parts = timeString.split(':');
//       final hour = int.parse(parts[0]);
//       final minute = int.parse(parts[1]);
//       final time = TimeOfDay(hour: hour, minute: minute);
//       return time.format(context);
//     } catch (e) {
//       return timeString;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () {
//             Navigator.of(context).pop();
//           },
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'University Bus Service',
//               style: TextStyle(
//                 color: ColorManager.darkGray,
//                 fontSize: 25,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             Text(
//               'Active Subscriptions / Package# 1',
//               style: TextStyle(color: Colors.grey, fontSize: 12),
//             ),
//           ],
//         ),
//       ),
//       body: FutureBuilder<UniSubscription>(
//         // Corrected type here
//         future: _subscriptionFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData) {
//             final subscription =
//             snapshot.data!; // Now 'subscription' is of type Subscription
//             // Assuming `subscription.status` determines if it's cancelled.
//             // You'll need to adjust this based on your actual `UniSubscription` model.
//             final bool isCancelled = subscription.status == 'cancelled';
//
//             return SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Image.asset(
//                           'assets/images/png/Shape.png',
//                           width: 25.6,
//                           height: 33,
//                           color: ColorManager.black,
//                         ),
//                         const SizedBox(width: 8),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Your Subscription',
//                               style: TextStyle(
//                                 color: ColorManager.black, // Changed to black
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             Text(
//                               'Details & Receipt',
//                               style: TextStyle(
//                                 color: ColorManager.black, // Changed to black
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         Text(
//                           'University Bus Service',
//                           style: TextStyle(
//                             color: ColorManager.black,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                         if (isCancelled) ...[
//                           const Spacer(),
//                           const Icon(Icons.cancel_outlined, color: Colors.red),
//                           const SizedBox(width: 5),
//                           Text(
//                             'Cancelled',
//                             style: TextStyle(
//                               color: Colors.red,
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       'Monthly Subscription',
//                       style: TextStyle(
//                         color: ColorManager.black,
//                         fontSize: 14,
//                         fontWeight: FontWeight.w300,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Divider(
//                       height: 23,
//                       thickness: 1,
//                       indent: 20,
//                       endIndent: 20,
//                       color: ColorManager.divider,
//                     ),
//                     _buildDetailRow(
//                       'Subscription ID No.',
//                       subscription.code,
//                       isHeaderDetail: true,
//                     ),
//                     // Updated call
//                     const Divider(
//                       height: 23,
//                       thickness: 1,
//                       indent: 20,
//                       endIndent: 20,
//                       color: ColorManager.divider,
//                     ),
//                     _buildDetailRow(
//                       'Subscription Date',
//                       _formatDate(subscription.subscriptionDate),
//                       isHeaderDetail: true,
//                     ),
//                     // Updated call
//                     const SizedBox(height: 10),
//
//                     // Corrected call for Renewal Date to match image alignment
//                     _buildDetailRow(
//                       'Renewal Date',
//                       _formatDate(subscription.subscriptionRenewalDate),
//                       isSubHeaderDetail: true,
//                       alignToEnd: true,
//                     ),
//                     if (isCancelled)
//                       _buildDetailRow(
//                         'Cancellation Date',
//                         _formatDate(subscription.cancellationDate!), // Assuming cancellationDate exists if cancelled
//                         isSubHeaderDetail: true,
//                         alignToEnd: true,
//                       ),
//                     const SizedBox(height: 20),
//
//                     const Divider(color: Colors.grey),
//                     const SizedBox(height: 20),
//
//                     const Text(
//                       'Subscription Plan Details',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black,
//                       ),
//                     ),
//                     const SizedBox(height: 17),
//
//                     const Text(
//                       'Destination',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black,
//                       ),
//                     ),
//                     const SizedBox(height: 14),
//
//                     // Corrected access to routePoints from the 'subscription' object and dynamic rendering
//                     ...(subscription.routePoints ?? []).asMap().entries.map((
//                         entry,
//                         ) {
//                       int index = entry.key;
//                       RoutePoint point = entry.value;
//                       bool isLastPoint =
//                           index == (subscription.routePoints?.length ?? 0) - 1;
//
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Icon based on whether it's the last point
//                               isLastPoint
//                                   ? Icon(Icons.circle, size: 10.0, color: ColorManager.black) // Pin icon for the last point
//                                   :  Icon(Icons.circle_outlined, size: 10.0, color: ColorManager.black),
//                               // Outlined circle for intermediate points
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Text(
//                                   isLastPoint
//                                       ? 'Location #${index + 1}: ${point.address}' // Label for the last point
//                                       : 'Location #${index + 1}: ${point.address}',
//                                   // Label for intermediate points
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 15.0,
//                                     color: ColorManager.black,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           // Dashed line for intermediate points only
//                           if (!isLastPoint)
//                             Padding(
//                               padding: const EdgeInsets.only(left: 4.5),
//                               // Adjust padding to align dashed line under the circle
//                               child: SizedBox(
//                                 height: 20, // Height of the dashed line
//                                 child: CustomPaint(
//                                   painter: DashedLinePainter(),
//                                 ),
//                               ),
//                             ),
//                           if (!isLastPoint) const SizedBox(height: 10),
//                           // Space between dashed line and next point
//                         ],
//                       );
//                     }).toList(),
//                     const SizedBox(height: 5),
//                     Row(
//                       children: [
//                         Image.asset('assets/images/png/route.png', width: 18, height: 18, color: ColorManager.black),
//                         const SizedBox(width: 8),
//                         Text(
//                           'Route 2: lorem ipsum dolor sit amet',
//                           style: const TextStyle(fontSize: 13, color: Colors.black, fontWeight: FontWeight.bold),
//                         ),
//                       ],
//                     ),
//                     const Divider(
//                       height: 35,
//                       thickness: 1,
//                       indent: 20,
//                       endIndent: 20,
//                       color: ColorManager.divider,
//                     ),
//                     const SizedBox(height: 20),
//
//                     const Text(
//                       'Selected Days & Times',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//
//                     // Copied and adapted from final_confirmation_content_university-bus.dart
//                     ...subscription.weekdays.expand((day) {
//                       final daySchedule =
//                       subscription.schedule.getDaySchedule(day);
//                       final departureTime =
//                       daySchedule != null ? _formatTime(daySchedule.departure) : 'N/A';
//                       final returnTime =
//                       daySchedule?.returns != null ? _formatTime(daySchedule!.returns!) : 'N/A';
//
//                       // Make the day name plural if it's not already
//                       String formattedDay =
//                           day.substring(0, 1).toUpperCase() + day.substring(1);
//                       if (!formattedDay.endsWith('s')) {
//                         formattedDay += 's';
//                       }
//
//                       return [
//                         _buildWeekDayItem(formattedDay, departureTime, returnTime)
//                       ];
//                     }).toList(),
//
//                     const SizedBox(height: 20),
//
//                     // Updated calls to _buildDetailRow for Subscription Paid Amount and Payment Method
//                     _buildDetailRow(
//                       'Subscription Paid Amount',
//                       '${subscription.total.toStringAsFixed(2)} SR',
//                       isHeaderDetail: true,
//                       alignToEnd: true,
//                     ),
//                     _buildDetailRow(
//                       'Payment Method',
//                       'By Card',
//                       isSubHeaderDetail: true,
//                       alignToEnd: true,
//                     ),
//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               ),
//             );
//           } else {
//             return const Center(child: Text('No subscription data available.'));
//           }
//         },
//       ),
//       bottomNavigationBar: FutureBuilder<UniSubscription>(
//         future: _subscriptionFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
//             final subscription = snapshot.data!;
//             // Conditionally display the button
//             if (subscription.status != 'cancelled') {
//               return Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: ElevatedButton(
//                   onPressed: () {
//                     // Handle cancel subscription
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red[600],
//                     padding: const EdgeInsets.symmetric(vertical: 15),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   child: const Text(
//                     'Cancel My Subscription',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               );
//             }
//           }
//           return const SizedBox.shrink(); // Hide the button if subscription is cancelled or data is not ready
//         },
//       ),
//     );
//   }
//
//   // Modified _buildDetailRow to handle various styling and alignment needs
//   Widget _buildDetailRow(
//       String label,
//       String value, {
//         bool isHeaderDetail = false,
//         bool isSubHeaderDetail = false,
//         bool alignToEnd = false,
//       }) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 0.0),
//       // No left padding here, controlled by parent
//       child: Row(
//         mainAxisAlignment:
//         alignToEnd ? MainAxisAlignment.spaceBetween : MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: isHeaderDetail ? 16 : 14,
//               color: ColorManager.black,
//               fontWeight: isHeaderDetail ? FontWeight.bold : FontWeight.normal,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: isHeaderDetail ? 16 : 14,
//               fontWeight: isHeaderDetail ? FontWeight.bold : FontWeight.normal,
//               color: ColorManager.darkGray,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Modified widget to display each weekday with check icon and times
//   Widget _buildWeekDayItem(String day, String departureTime, String returnTime) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Icon(Icons.check, size: 18, color: ColorManager.black), // Check icon
//               const SizedBox(width: 8),
//               Text(
//                 day,
//                 style: const TextStyle(
//                     fontSize: 14,
//                     color: Colors.black,
//                     fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//           Padding(
//             padding: const EdgeInsets.only(left: 26.0),
//             // Align times with the text above
//             child: Column(
//               children: [
//                 _buildTimeDetailRow(
//                     'Departure', departureTime, ('assets/images/png/Departure.png')),
//                 _buildTimeDetailRow(
//                     'Return', returnTime, ('assets/images/png/return.png')),
//               ],
//             ),
//           ),
//           const SizedBox(height: 10), // Spacing between days
//         ],
//       ),
//     );
//   }
//
//   // Modified _buildTimeDetailRow to use Image.asset
//   Widget _buildTimeDetailRow(String label, String value, String imagePath) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         children: [
//           Image.asset(
//             // Replaced Icon with Image.asset
//             imagePath,
//             width: 10, // Set desired width
//             height: 10, // Set desired height
//             color: ColorManager
//                 .black, // Apply color if your image is a monochrome icon
//           ),
//           const SizedBox(width: 8),
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 14,
//               color: Colors.black,
//               fontWeight: FontWeight.normal,
//             ),
//           ),
//           const Spacer(),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 14,
//               color: ColorManager.black,
//               fontWeight: FontWeight.normal,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }