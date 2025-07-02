import 'package:flutter/material.dart';

import '../privateCar/Subscription_private_car_package/models.dart';
import '../resources/color_manager.dart';


class FinalConfirmationContentUniversityBus extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback onDone;

  const FinalConfirmationContentUniversityBus({
    Key? key,
    required this.subscription,
    required this.onDone,
  }) : super(key: key);

  // Helper function to format date strings (copied from subscription_details.dart)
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

  // Helper function to get month name (copied from subscription_details.dart)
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

  // Helper function to format time strings (copied from subscription_details.dart)
  String _formatTime(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String period = dateTime.hour < 12 ? 'AM' : 'PM';
      int hour = dateTime.hour % 12;
      if (hour == 0) hour = 12;
      String minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute $period';
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine pick-up and drop-off addresses/times
    // This assumes specific address IDs or order. Adjust logic if needed.
    // For simplicity, let's assume the first address in the list is pick-up
    // and the second is drop-off, if available.
    String pickUpAddress = subscription.addresses.isNotEmpty
        ? subscription.addresses.first.address
        : 'N/A';
    String dropOffAddress = subscription.addresses.length > 1
        ? subscription.addresses[1].address
        : 'N/A';

    String pickUpTime = subscription.time.isNotEmpty
        ? _formatTime(subscription.time.first.time)
        : 'N/A';
    String dropOffTime = subscription.time.length > 1
        ? _formatTime(subscription.time[1].time)
        : 'N/A';

    // Modify this to directly pass the list of weekdays for the new layout
    List<String> formattedDays = subscription.weekdays.map((day) =>
    day.substring(0, 1).toUpperCase() + day.substring(1)).toList();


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
            pickUpAddress,
            dropOffAddress,
            formattedDays, // Pass the list of formatted days
          ),
          const SizedBox(height: 20),
          // _buildScheduledRideSection( // This section is replaced by the content in _buildSubscriptionPlanDetailsSection
          //   pickUpTime,
          //   dropOffTime,
          // ),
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
                  text: 'Your Payment for Private Car Monthly Subscription is now still Pending.',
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
              'assets/images/png/Shape.png', // Assuming this asset exists and is the document icon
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
        const SizedBox(height: 17), // Added spacing
        Text('University Bus Service',style: TextStyle(color: ColorManager.darkGray,fontSize: 16,fontWeight: FontWeight.w700),),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),        _buildDetailRow('Subscription ID No.', subscriptionId, Colors.black, isBold: true), // isBold set to false as per image
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),        _buildDetailRow('Subscription Date', subscriptionDate, Colors.black, isBold: true), // isBold set to false as per image
        SizedBox(height: 8,),
        _buildDetailRow('Renewal Date', renewalDate, Colors.grey, isBold: false), // isBold set to false as per image
      ],
    );
  }

  Widget _buildSubscriptionPlanDetailsSection(String pickUpAddress, String dropOffAddress, List<String> selectedDays) {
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
        _buildSectionTitle('Destination'),
        _buildLocationDetails(pickUpAddress, dropOffAddress), // Combined pick-up and drop-off
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),        _buildSectionTitle('Selected Days & Times'),
        // Use a loop to call _buildWeekDayItem for each day
        _buildWeekDayItem('Sundays', '9:00 AM', '3:30 PM'),
        _buildWeekDayItem('Mondays', '10:00 AM', '4:30 PM'),
        _buildWeekDayItem('Tuesdays', '8:00 AM', '2:30 PM'),
        _buildWeekDayItem('Wednesdays', '10:00 AM', '3:30 PM'),
      ],
    );
  }

  // Removed _buildScheduledRideSection as its content is now part of _buildSubscriptionPlanDetailsSection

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

  Widget _buildLocationDetails(String pickUpAddress, String dropOffAddress) {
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
                    'Location#1 lorem ipsum dolor sit amet...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color:ColorManager.black,
                    ),
                  ),
                  const SizedBox(height: 25), // Adjusted spacing
                  Text(
                    'Location#2 lorem ipsum dolor sit amet...',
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
        const SizedBox(height: 10), // Spacing after locations
        Row(
          children: [
            Image.asset('assets/images/png/route.png', width: 18, height: 18, color: ColorManager.black),
            // Icon(
            //   Icons.alt_route, // Icon for route
            //   color: ColorManager.black,
            //   size: 18,
            // ),
            const SizedBox(width: 8),
            Text(
              'Route 2: lorem ipsum dolor sit amet',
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

  // Modified widget to display each weekday with check icon and times
  Widget _buildWeekDayItem(String day, String departureTime, String returnTime) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.check, size: 18, color: ColorManager.black), // Check icon
              const SizedBox(width: 8),
              Text(
                day,
                style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26.0), // Align times with the text above
            child: Column(
              children: [
                _buildTimeDetailRow('Departure', departureTime,('assets/images/png/Departure.png') ),
                _buildTimeDetailRow('Return', returnTime, ('assets/images/png/return.png')),
              ],
            ),
          ),
          const SizedBox(height: 10), // Spacing between days
        ],
      ),
    );
  }

  Widget _buildTimeDetailRow(String label, String value, String imagePath) { // Changed IconData icon to String imagePath
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Image.asset( // Replaced Icon with Image.asset
            imagePath,
            width: 10, // Set desired width
            height: 10, // Set desired height
            color: ColorManager.black, // Apply color if your image is a monochrome icon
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

// Custom Painter for Dashed Line (from the original code, assuming it exists)
class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = ColorManager.black // Use ColorManager.black for the dashed line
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