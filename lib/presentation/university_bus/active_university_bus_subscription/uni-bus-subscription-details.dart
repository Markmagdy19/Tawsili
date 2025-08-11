import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:intl/intl.dart';
import '../../privateCar/cancel-private-car-subscription/cancel subscription_screen.dart';
import '../../privateCar/cancel-private-car-subscription/cancel_confirmation_screen.dart';
import 'api_service.dart';
import 'models.dart';

class UniBusSubscriptionDetailsScreen extends StatefulWidget {
  const UniBusSubscriptionDetailsScreen({
    super.key,
    required this.subscriptionId,
  });

  final String subscriptionId;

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
    _subscriptionFuture =
        _apiService.fetchSubscriptionDetails(widget.subscriptionId);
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

  // Helper function to format time strings
  String _formatTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      return 'N/A';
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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'University Bus Service',
              style: TextStyle(
                color: ColorManager.darkGray,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Active Subscriptions / Package# 1',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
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
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/images/png/Shape.png',
                          width: 25.6, height: 33, color: ColorManager.black),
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
                          SizedBox(
                            height: 10,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                    subscription.serviceType ?? 'N/A',
                    style: TextStyle(
                      color: ColorManager.darkGray,
                      fontSize: 13,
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
                  _buildDetailRow('Subscription ID No.', subscription.code),
                  const SizedBox(height: 10),
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow('Subscription Date',
                      _formatDate(subscription.subscriptionDate)),
                  const SizedBox(height: 5),
                  _buildSubDetailRow('Renewal Date',
                      _formatDate(subscription.subscriptionRenewalDate)),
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
                  _buildDestinationSection(subscription),
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 10),
                  const Text(
                    'Selected Days & Times',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 17),

                  // DYNAMICALLY BUILD THE SCHEDULE
                  _buildScheduleSection(subscription),
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 10),

                  _buildSubscriptionPaidAmountSection(

                    '${subscription.total.toStringAsFixed(2)} SAR',
                    'By Card',
                  ),
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 40),

                  _buildCancelButton(context),
                  const SizedBox(height: 20),


                ],
              ),
            );
          } else {
            return const Center(child: Text('No subscription details found.'));
          }
        },
      ),
    );
  }

  Widget _buildSubscriptionPaidAmountSection(String paidAmount, String paymentMethod) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow('Subscription Paid Amount', paidAmount, ),
        const SizedBox(height: 5),
        _buildDetailRow('Payment Method', paymentMethod,),
      ],
    );
  }





  Widget _buildScheduleSection(UniSubscription subscription) {
    final departureSchedule = subscription.departureRoute.schedule;
    final returnSchedule = subscription.returnRoute.schedule;

    // Get a sorted list of days to ensure consistent order
    final sortedDays = departureSchedule.keys.toList()..sort();

    List<Widget> scheduleItems = [];
    for (var day in sortedDays) {
      final departureTime = departureSchedule[day]!;
      final returnTime = returnSchedule[day] ?? 'N/A'; // Handle if a return time is missing

      // Add the day item
      scheduleItems.add(
        _buildWeekDayItem(
          day.substring(0, 1).toUpperCase() + day.substring(1), // Capitalize day
          _formatTime(departureTime),
          _formatTime(returnTime),
        ),
      );

      // Add a divider after each item, except the last one
      if (day != sortedDays.last) {
        scheduleItems.add(
          const Divider(
            height: 35,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),
        );
      }
    }

    return Column(children: scheduleItems);
  }

  Widget _buildRouteSection(String title, RouteDetails route) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.darkGray.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          _buildDetailRow('Route:', route.name),
          const SizedBox(height: 8),
          const Text(
            'Stops:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ColorManager.darkGray,
            ),
          ),
          const SizedBox(height: 8),
          ...route.points.map((point) => _checkDaysPoint(point.address)).toList(),
        ],
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 283,
        height: 60,
        child: ElevatedButton(
          onPressed: () async {
            // Get the subscription ID from the widget
            final subscriptionId = widget.subscriptionId;

            // Show a loading indicator (optional but good for user experience)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cancelling subscription...')),
            );

            try {
              // Call the new cancelSubscription method from your API service
              await _apiService.cancelSubscription(subscriptionId);

              // On success, show a success message and potentially navigate back
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Subscription cancelled successfully!')),
              );
              Navigator.push(context, MaterialPageRoute(builder: (context) => CancellationSuccessScreen(subscriptionId: subscriptionId,subscriptionTitle: 'University Bus Service'))); // Go back to the previous screen
            } catch (e) {
              // On error, show an error message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to cancel subscription: ${e.toString()}')),
              );
            }
          },

          style: ElevatedButton.styleFrom(
            backgroundColor: ColorManager.red,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: ColorManager.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: ColorManager.darkGray,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, top: 4.0, bottom: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: ColorManager.darkGray,
              fontWeight: FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: ColorManager.darkGray,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkDaysPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 4),
      child: Row(
        children: [
          Icon(Icons.check, size: 16.0, color: ColorManager.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: ColorManager.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashedText(String pickUpText, String dropOffText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              SizedBox(height: 5),
              Icon(
                Icons.circle_outlined,
                color: ColorManager.black,
                size: 10,
              ),
              SizedBox(
                height: 40,
                child: CustomPaint(
                  painter: DashedLinePainter(),
                ),
              ),
              Icon(
                Icons.circle,
                color: ColorManager.black,
                size: 10,
              ),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Pick up Location: $pickUpText",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 25),
                Text(
                  "Drop off Location: $dropOffText",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationSection(UniSubscription subscription) {
    final pickUpAddress = subscription.departureRoute.points.first.address;
    final dropOffAddress = subscription.returnRoute.points.first.address;
    final SubscriptionRoute = subscription.departureRoute.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Destination',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        _buildDashedText(pickUpAddress, dropOffAddress),
        const SizedBox(height: 10), // Spacing after locations
        Row(
          children: [
            Image.asset('assets/images/png/route.png',
                width: 18, height: 18, color: ColorManager.black),
            const SizedBox(width: 8),
            Text(
              'Route 1:   $SubscriptionRoute',
              style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black,
                  fontWeight: FontWeight.bold),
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
      ],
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
                _buildTimeDetailRow('Departure', departureTime,
                    'assets/images/png/Departure.png'),
                _buildTimeDetailRow(
                    'Return', returnTime, 'assets/images/png/return.png'),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildTimeDetailRow(String label, String time, String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Image.asset(
            imagePath,
            width: 15,
            height: 15,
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
            time,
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

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 9, dashSpace = 5, startY = 0;
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;
    while (startY < size.height) {
      canvas.drawLine(
        Offset(0, startY),
        Offset(0, startY + dashWidth),
        paint,
      );
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}