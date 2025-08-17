import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import '../../privateCar/Subscription_private_car_package/API_service.dart';
import 'models.dart';

class CancelledSubscriptionUniDetailsScreen extends StatefulWidget {
  final String subscriptionId;

  const CancelledSubscriptionUniDetailsScreen({super.key, required this.subscriptionId});
  @override
  State<CancelledSubscriptionUniDetailsScreen> createState() => _CancelledSubscriptionUniDetailsScreenState();
}

class _CancelledSubscriptionUniDetailsScreenState extends State<CancelledSubscriptionUniDetailsScreen> {
  Future<UniSubscription>? _subscriptionFuture;
  final ApiServiceDetails _apiService = ApiServiceDetails();

  @override
  void initState() {
    super.initState();
    _subscriptionFuture = _apiService.getUniSubscriptionDetails(widget.subscriptionId);
  }

  String _formatDate(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String day = dateTime.day.toString();
      if (day.endsWith('1') && day != '11') {
        day += 'st';
      } else if (day.endsWith('2') && day != '12') {
        day += 'nd';
      } else if (day.endsWith('3') && day != '13') {
        day += 'rd';
      } else {
        day += 'th';
      }

      String month = _getMonthName(dateTime.month);
      return '$day $month, ${dateTime.year}';
    } catch (e) {
      return dateTimeString;
    }
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'January';
      case 2:
        return 'February';
      case 3:
        return 'March';
      case 4:
        return 'April';
      case 5:
        return 'May';
      case 6:
        return 'June';
      case 7:
        return 'July';
      case 8:
        return 'August';
      case 9:
        return 'September';
      case 10:
        return 'October';
      case 11:
        return 'November';
      case 12:
        return 'December';
      default:
        return '';
    }
  }

  String _formatTime(String timeString) {
    try {
      final parts = timeString.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final period = hour < 12 ? 'AM' : 'PM';
      final formattedHour = hour % 12 == 0 ? 12 : hour % 12;
      final formattedMinute = minute.toString().padLeft(2, '0');
      return '$formattedHour:$formattedMinute $period';
    } catch (e) {
      return timeString;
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
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/images/png/Shape.png', width: 25.6, height: 33, color: ColorManager.red),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Subscription',
                              style: TextStyle(
                                color: ColorManager.red,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Details & Receipt',
                              style: TextStyle(
                                color: ColorManager.red,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "University Bus Service",
                      style: TextStyle(
                        color: ColorManager.darkGray,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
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
                    _buildDetailRow('Subscription ID No.', subscription.code, isMainDetail: true),
                    const SizedBox(height: 10),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    _buildDetailRow('Subscription Date', _formatDate(subscription.subscriptionDate), isMainDetail: true),
                    const SizedBox(height: 5),
                    _buildDetailRow('Cancellation Date', _formatDate(subscription.subscriptionRenewalDate), isSubDetail: true),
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
                    // FIX: Use subscription.departureRoute.points instead of UniSubscription.addresses
                    // FIX: Use address.address instead of address.title
                    ...subscription.departureRoute.points.map((address) => _checkDaysPoint('Address: ${address.address}')).toList(),
                    const SizedBox(height: 5),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Selected Days ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // FIX: Use subscription.departureRoute.schedule.keys
                    ...subscription.departureRoute.schedule.keys.map((day) => _checkDaysPoint(day.substring(0, 1).toUpperCase() + day.substring(1))).toList(),
                    const SizedBox(height: 15),
                    const Text(
                      'Scheduled Ride',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // FIX: The original code iterates over UniSubscription.time which doesn't exist and attempts to match an addressId which isn't in the schedule data.
                    // This new code iterates through the `schedule` map entries to show the day and time.
                    ...subscription.departureRoute.schedule.entries.map((entry) {
                      return _buildScheduleRow(entry.key, _formatTime(entry.value));
                    }).toList(),
                    const SizedBox(height: 5),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    const SizedBox(height: 20),
                    _buildDetailRow('Subscription Paid Amount', '${subscription.total.toStringAsFixed(2)} SR', isMainDetail: true),
                    const SizedBox(height: 10),
                    _buildDetailRow('Payment Method', 'By Card', isSubDetail: true),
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
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMainDetail = false, bool isSubDetail = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubDetail ? 10.0 : 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: isMainDetail ? ColorManager.black : ColorManager.red,
              fontWeight: isMainDetail ? FontWeight.bold : FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isMainDetail ? FontWeight.bold : FontWeight.normal,
              color: isMainDetail ? ColorManager.darkGray : ColorManager.darkGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkDaysPoint(String text, {bool isSubBullet = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubBullet ? 30.0 : 0.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check, size: 16.0, color: ColorManager.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: isSubBullet ? ColorManager.darkGray : ColorManager.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleRow(String day, String time) {
    return Padding(
      padding: const EdgeInsets.only(left: 0.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.circle,
            size: 10.0,
            color: ColorManager.black,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${day.substring(0, 1).toUpperCase() + day.substring(1)}: $time',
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

  // The original _buildBoldPoint function is no longer used, but kept for completeness
  // as it was part of the original code.
  Widget _buildBoldPoint(String text, {bool isSubBullet = false, required bool isPickup}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubBullet ? 20.0 : 0.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPickup ? Icons.circle_outlined : Icons.circle,
            size: 10.0,
            color: ColorManager.black,
          ),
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
}