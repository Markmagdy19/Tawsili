import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:intl/intl.dart';
import '../../privateCar/cancel-private-car-subscription/cancel_confirmation_screen.dart';
import '../API/route-api-service.dart';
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
                  // This part remains the same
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
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow('Subscription ID No.', subscription.code),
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

                  // MODIFIED SECTION STARTS HERE
                  _buildSubscriptionPlanDetails(subscription),
                  // MODIFIED SECTION ENDS HERE

                  _buildSubscriptionPaidAmountSection(
                    '${subscription.total.toStringAsFixed(2)} SR', // Image shows SR instead of SAR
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

  // NEW WIDGET to build the entire "Subscription Plan Details" section
  Widget _buildSubscriptionPlanDetails(UniSubscription subscription) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

        // Departure Section
        _buildTripSection(
          title: 'Departure',
          imagePath: 'assets/images/png/Departure.png',
    route: subscription.departureRoute,
        ),
        const SizedBox(height: 24),
        // Return Section
        _buildTripSection(
          title: 'Return',

          imagePath: 'assets/images/png/return.png', // The new parameter

          route: subscription.returnRoute,
        ),
        const SizedBox(height: 16),
      ],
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











  Widget _buildTripSection({
    required String title,
    required String imagePath,
    required RouteDetails route,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(imagePath, width: 24, height: 24, color: Colors.black),            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStopsVisualizer(route.points),
        const SizedBox(height: 16),
        Row(
          children: [
            Image.asset('assets/images/png/route.png',
                width: 18, height: 18, color: ColorManager.black),
            const SizedBox(width: 8),
            Text(
              route.name,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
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
        ...route.schedule.entries.map((entry) {
          final day = entry.key;
          final time = entry.value;
          return _buildDayTimeRow(
            day.substring(0, 1).toUpperCase() + day.substring(1),
            _formatTime(time),
          );
        }).toList(),
      ],
    );
  }

  // NEW WIDGET to display stops with circles and a dashed line
  Widget _buildStopsVisualizer(List<RoutePoint> points) {
    if (points.length < 2) return const SizedBox.shrink(); // Needs at least a start and end point

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            const SizedBox(height: 5),
            const Icon(Icons.circle_outlined, color: Colors.black, size: 10),
            SizedBox(
              height: 25,
              child: CustomPaint(
                painter: DashedLinePainter(),
              ),
            ),
            const Icon(Icons.circle, color: Colors.black, size: 10),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                points.first.address,
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 20),
              Text(
                points.last.address,
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // NEW WIDGET to display a single day and time row
  Widget _buildDayTimeRow(String day, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(Icons.check, size: 20, color: Colors.black),
          const SizedBox(width: 8),
          Text(
            day,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            time,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPaidAmountSection(
      String paidAmount, String paymentMethod) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Subscription Paid Amount', paidAmount),
          const SizedBox(height: 5),
          _buildDetailRow('Payment Method', paymentMethod),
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
            final subscriptionId = widget.subscriptionId;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cancelling subscription...')),
            );

            try {
              await _apiService.cancelSubscription(subscriptionId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Subscription cancelled successfully!')),
              );
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => CancellationSuccessScreen(
                          subscriptionId: subscriptionId,
                          subscriptionTitle: 'University Bus Service')));
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content:
                    Text('Failed to cancel subscription: ${e.toString()}')),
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
}

// This custom painter is used by the new _buildStopsVisualizer widget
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