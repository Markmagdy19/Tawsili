import 'package:flutter/material.dart';

import '../resources/color_manager.dart';
import 'active_university_bus_subscription/models.dart';


class FinalConfirmationContentUniversityBus extends StatelessWidget {
  final UniSubscription subscription;
  final VoidCallback onDone;

  const FinalConfirmationContentUniversityBus({
    super.key,
    required this.subscription,
    required this.onDone,
  });


  String _formatDate(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String day = dateTime.day.toString();
      if (day.endsWith('1') && day != '11') day += 'st';
      else if (day.endsWith('2') && day != '12') day += 'nd';
      else if (day.endsWith('3') && day != '13') day += 'rd';
      else day += 'th';

      String month = _getMonthName(dateTime.month);
      return '$day $month, ${dateTime.year}';
    } catch (e) {
      return dateTimeString;
    }
  }

  // Helper function to get month name
  String _getMonthName(int month) {
    switch (month) {
      case 1: return 'January';
      case 2: return 'February';
      case 3: return 'March';
      case 4: return 'April';
      case 5: return 'May';
      case 6: return 'June';
      case 7: return 'July';
      case 8: return 'August';
      case 9: return 'September';
      case 10: return 'October';
      case 11: return 'November';
      case 12: return 'December';
      default: return '';
    }
  }

  // Helper function to format time strings
  String _formatTime(String timeString) {
    // The schedule map contains "day": "HH:MM" format.
    // We can assume it's a 24-hour format and convert it.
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
    // Access data from the UniSubscription model
    final departureRoute = subscription.departureRoute;
    final returnRoute = subscription.returnRoute;

    final departureAddress = departureRoute.points.isNotEmpty
        ? departureRoute.points.first.address
        : 'N/A';
    final returnAddress = returnRoute.points.isNotEmpty
        ? returnRoute.points.first.address
        : 'N/A';

    final weekdays = departureRoute.schedule.keys.toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSuccessMessage(),
          const Divider(
            height: 35,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),
          _buildSubscriptionDetailsSection(
            subscription.code,
            _formatDate(subscription.subscriptionDate),
            _formatDate(subscription.subscriptionRenewalDate),
          ),
          const Divider(
            height: 35,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),
          _buildSubscriptionPlanDetailsSection(
            departureAddress,
            returnAddress,
            departureRoute,
            returnRoute,
            weekdays,
          ),
          const SizedBox(height: 20),
          _buildSubscriptionPaidAmountSection(
            '${subscription.total.toStringAsFixed(2)} SAR',
            'By Card',
          ),
          const SizedBox(height: 40),
          _buildDoneButton(),
        ],
      ),
    );
  }

  // Existing helper widgets remain largely the same, but access new properties.

  Widget _buildSuccessMessage() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 15,
                color: Colors.blue.shade800,
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: 'Your Payment for University Bus Subscription is now still Pending.',
                  style: TextStyle(fontWeight: FontWeight.w700,fontSize: 16,color: ColorManager.blue,fontFamily: 'Poppins'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionDetailsSection(String subscriptionId, String subscriptionDate, String renewalDate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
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
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: ColorManager.black,
                  ),
                ),
                Text(
                  'Details & Receipt',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 17),
        Text('University Bus Service',style: TextStyle(color: ColorManager.darkGray,fontSize: 16,fontWeight: FontWeight.w700),),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildDetailRow('Subscription ID No.', subscriptionId, Colors.black, isBold: true),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildDetailRow('Subscription Date', subscriptionDate, Colors.black, isBold: true),
        SizedBox(height: 8,),
        _buildDetailRow('Renewal Date', renewalDate, Colors.grey, isBold: false),
      ],
    );
  }

  Widget _buildSubscriptionPlanDetailsSection(
      String departureAddress,
      String returnAddress,
      RouteDetails departureRoute,
      RouteDetails returnRoute,
      List<String> weekdays,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subscription Plan Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),

        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),

        _buildSectionTitle('Destination'),
        _buildLocationDetails(departureAddress, returnAddress, departureRoute.name),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildSectionTitle('Selected Days & Times'),
        ...weekdays.map((day) {
          final formattedDay = day.substring(0, 1).toUpperCase() + day.substring(1);
          final departureTime = departureRoute.schedule[day] ?? 'N/A';
          final returnTime = returnRoute.schedule[day] ?? 'N/A';
          return _buildWeekDayItem(
            formattedDay,
            _formatTime(departureTime),
            _formatTime(returnTime),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSubscriptionPaidAmountSection(String paidAmount, String paymentMethod) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow('Subscription Paid Amount', paidAmount, Colors.blue, isBold: true),
        const SizedBox(height: 5),
        _buildDetailRow('Payment Method', paymentMethod, ColorManager.darkGray),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: 14,
            color: ColorManager.black,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildLocationDetails(String pickUpAddress, String dropOffAddress, String routeName) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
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
                    pickUpAddress,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color:ColorManager.black,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    dropOffAddress,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color:ColorManager.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Image.asset('assets/images/png/route.png', width: 18, height: 18, color: ColorManager.black),
            const SizedBox(width: 8),
            Text(
              routeName,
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
                style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26.0),
            child: Column(
              children: [
                _buildTimeDetailRow('Departure', departureTime,('assets/images/png/Departure.png') ),
                _buildTimeDetailRow('Return', returnTime, ('assets/images/png/return.png')),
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

  Widget _buildDoneButton() {
    return Center(
      child: ElevatedButton(
        onPressed: onDone,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child: const Text(
          'Done',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = ColorManager.black
      ..strokeWidth = 1;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}