import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:intl/intl.dart';
import '../../School_bus/school-bus-tracking.dart'; // This import might be specific to your project, ensure it's correct.
import 'api_service.dart';
import 'models.dart'; // Import the models file

class UniBusSubscriptionDetailsScreen extends StatefulWidget {
  const UniBusSubscriptionDetailsScreen({super.key});

  @override
  State<UniBusSubscriptionDetailsScreen> createState() =>
      _UniBusSubscriptionDetailsScreenState();
}

class _UniBusSubscriptionDetailsScreenState
    extends State<UniBusSubscriptionDetailsScreen> {
  Future<UniSubscription>? _subscriptionFuture;
  final FetchUniBusApiServiceDetails _apiService =
  FetchUniBusApiServiceDetails();

  @override
  void initState() {
    super.initState();
    _subscriptionFuture = _apiService.fetchSubscriptionDetails("5");
  }

  // Helper function to format date strings
  String _formatDate(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      return DateFormat(
        'd\'${_getDaySuffix(dateTime.day)}\' MMMM, yyyy',
      ).format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  // Corrected: Helper function to format time strings to accept nullable String?
  String _formatTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) {
      return 'N/A'; // Return a default value if the time string is null or empty
    }
    try {
      final DateTime dateTime = DateTime.parse(timeString);
      return DateFormat('hh:mm a').format(dateTime); // Format to "04:00 PM"
    } catch (e) {
      return timeString; // Return original if parsing fails
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'University Bus Service',
              style: TextStyle(
                color: ColorManager.darkGray, // Changed from darkGray to darkGrey based on common naming convention in your code
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Active Subscriptions / Package# 1',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
      body: FutureBuilder<UniSubscription>(
        future: _subscriptionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final subscription = snapshot.data!;
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/png/Shape.png',
                          width: 25.6,
                          height: 33,
                          color: ColorManager.black,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Subscription',
                              style: TextStyle(
                                color: ColorManager.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Details & Receipt',
                              style: TextStyle(
                                color: ColorManager.black,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'University Bus Service',
                      style: TextStyle(
                        color: ColorManager.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Monthly Subscription',
                      style: TextStyle(
                        color: ColorManager.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    _buildDetailRow(
                      'Subscription ID No.',
                      subscription.code,
                      isHeaderDetail: true,
                    ),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    _buildDetailRow(
                      'Subscription Date',
                      _formatDate(subscription.subscriptionDate),
                      isHeaderDetail: true,
                    ),
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      'Renewal Date',
                      _formatDate(subscription.subscriptionRenewalDate),
                      isSubHeaderDetail: true,
                      alignToEnd: true,
                    ),
                    const SizedBox(height: 20),
                    const Divider(color: Colors.grey),
                    const SizedBox(height: 20),
                    const Text(
                      'Subscription Plan Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 17),
                    const Text(
                      'Destination',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Displaying Departure Route Points
                    ...subscription.departureRoute.points.asMap().entries.map((entry) {
                      int index = entry.key;
                      RoutePoint point = entry.value;
                      bool isLastPoint = index == subscription.departureRoute.points.length - 1;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              isLastPoint
                                  ? Icon(Icons.circle, size: 10.0, color: ColorManager.black)
                                  : Icon(Icons.circle_outlined, size: 10.0, color: ColorManager.black),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isLastPoint
                                      ? 'Route ${subscription.departureRoute.id}: ${point.address}'
                                      : 'Location #${index + 1}: ${point.address}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15.0,
                                    color: ColorManager.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!isLastPoint)
                            Padding(
                              padding: const EdgeInsets.only(left: 4.5),
                              child: SizedBox(
                                height: 20,
                                child: CustomPaint(
                                  painter: DashedLinePainter(),
                                ),
                              ),
                            ),
                          if (!isLastPoint) const SizedBox(height: 10),
                        ],
                      );
                    }).toList(),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Image.asset('assets/images/png/route.png', width: 18, height: 18, color: ColorManager.black),
                        const SizedBox(width: 8),
                        Text(
                          'Route ${subscription.departureRoute.id}: ${subscription.departureRoute.name}',
                          style: const TextStyle(fontSize: 13, color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        const Divider(
                          height: 35,
                          thickness: 1,
                          indent: 20,
                          endIndent: 20,
                          color: ColorManager.divider,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Selected Days & Times',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Copied and adapted from final_confirmation_content_university-bus.dart
                    ...subscription.weekdays.expand((day) {
                      final dayScheduleTime =
                      subscription.departureRoute.schedule.getDaySchedule(day);
                      final departureTime =
                      _formatTime(dayScheduleTime); // This now handles null
                      final returnTime =
                      _formatTime(subscription.returnRoute.schedule.getDaySchedule(day)); // This now handles null

                      String formattedDay =
                          day.substring(0, 1).toUpperCase() + day.substring(1);
                      if (!formattedDay.endsWith('s')) {
                        formattedDay += 's';
                      }

                      return [
                        _buildWeekDayItem(formattedDay, departureTime, returnTime)
                      ];
                    }).toList(),
                    const SizedBox(height: 20),
                    _buildDetailRow(
                      'Subscription Paid Amount',
                      '${subscription.total?.toStringAsFixed(2) ?? '0.00'} SR', // Using null-aware access and default
                      isHeaderDetail: true,
                      alignToEnd: true,
                    ),
                    _buildDetailRow(
                      'Payment Method',
                      'By Card',
                      isSubHeaderDetail: true,
                      alignToEnd: true,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text('No subscription data available.'));
          }
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            // Handle cancel subscription
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[600],
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Cancel My Subscription',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      String label,
      String value, { // Value is already non-nullable due to `?? 'N/A'` usage
        bool isHeaderDetail = false,
        bool isSubHeaderDetail = false,
        bool alignToEnd = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(left: 0.0),
      child: Row(
        mainAxisAlignment:
        alignToEnd ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isHeaderDetail ? 16 : 14,
              color: ColorManager.black,
              fontWeight: isHeaderDetail ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isHeaderDetail ? 16 : 14,
              fontWeight: isHeaderDetail ? FontWeight.bold : FontWeight.normal,
              color: ColorManager.darkGray, // Changed from darkGray to darkGrey
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekDayItem(String day, String departureTime, String returnTime) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.check, size: 18, color: ColorManager.black),
              const SizedBox(width: 8),
              Text(
                day,
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26.0),
            child: Column(
              children: [
                _buildTimeDetailRow(
                    'Departure', departureTime, ('assets/images/png/Departure.png')),
                _buildTimeDetailRow(
                    'Return', returnTime, ('assets/images/png/return.png')),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildTimeDetailRow(String label, String value, String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Image.asset(
            imagePath,
            width: 10,
            height: 10,
            color: ColorManager.black,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.normal,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: ColorManager.black,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// Ensure DashedLinePainter is defined or imported,
// otherwise this will cause an error.
class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startX = 0;
    final paint = Paint()
      ..color = Colors.grey // Or your desired color
      ..strokeWidth = 1;
    while (startX < size.height) {
      canvas.drawLine(Offset(0, startX), Offset(0, startX + dashWidth), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}