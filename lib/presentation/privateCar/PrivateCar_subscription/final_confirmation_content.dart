import 'package:flutter/material.dart';
import '../Subscription_private_car_package/models.dart';

class FinalConfirmationContent extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback onDone;

  const FinalConfirmationContent({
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

    // For 'selectedDaysPerWeek', we need to transform the 'weekdays' list
    List<Map<String, String>> formattedDays = [
      {'week': 'Every Week', 'days': subscription.weekdays.map((day) =>
      day.substring(0, 1).toUpperCase() + day.substring(1)).join(', ')},
    ];


    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(15.0),
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSuccessMessage(),
          const SizedBox(height: 20),
          _buildSubscriptionDetailsSection(
            subscription.code,
            _formatDate(subscription.subscriptionDate),
            _formatDate(subscription.subscriptionRenewalDate),
          ),
          const SizedBox(height: 20),
          _buildSubscriptionPlanDetailsSection(
            pickUpAddress,
            dropOffAddress,
            formattedDays,
          ),
          const SizedBox(height: 20),
          _buildScheduledRideSection(
            pickUpTime,
            dropOffTime,
          ),
          const SizedBox(height: 20),
          _buildSubscriptionPaidAmountSection(
            '${subscription.total.toStringAsFixed(2)} SAR',
            'By Card', // Payment method is static as per your previous code
          ),
          const SizedBox(height: 40),
          _buildDoneButton(),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, color: Colors.blue.shade800, size: 24),
          const SizedBox(width: 10),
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
                    text: 'Your Payment is successful & your Private Car Monthly Subscription ',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: 'is now confirmed!',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionDetailsSection(String subscriptionId, String subscriptionDate, String renewalDate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.receipt_long, color: Colors.black54, size: 20),
            const SizedBox(width: 8),
            Text(
              'Your Subscription',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        Text(
          'Details & Receipt',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 15),
        _buildDetailRow('Subscription ID No.', subscriptionId, Colors.black87),
        const SizedBox(height: 10),
        _buildDetailRow('Subscription Date', subscriptionDate, Colors.black87),
        _buildDetailRow('Renewal Date', renewalDate, Colors.grey),
      ],
    );
  }

  Widget _buildSubscriptionPlanDetailsSection(String pickUpAddress, String dropOffAddress, List<Map<String, String>> selectedDaysPerWeek) {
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
        _buildBulletText('Pick-Up: $pickUpAddress'),
        _buildBulletText('Drop-Off: $dropOffAddress'),
        const SizedBox(height: 15),
        _buildSectionTitle('Selected Days per Week'),
        ...selectedDaysPerWeek.map((data) =>
            _buildWeekDaysSummary(data['week']!, data['days']!)).toList(),
      ],
    );
  }

  Widget _buildScheduledRideSection(String pickUpTime, String dropOffTime) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Scheduled Ride'),
        _buildBulletText('Pick-Up Time: $pickUpTime'),
        _buildBulletText('Drop-Off Time: $dropOffTime'),
      ],
    );
  }

  Widget _buildSubscriptionPaidAmountSection(String paidAmount, String paymentMethod) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow('Subscription Paid Amount', paidAmount, Colors.blue, isBold: true),
        const SizedBox(height: 5),
        _buildDetailRow('Payment Method', paymentMethod, Colors.black54),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 1,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              color: valueColor,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
            overflow: TextOverflow.ellipsis,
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
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildBulletText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, size: 8, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekDaysSummary(String week, String days) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.circle, size: 8, color: Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  week,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              days,
              style: const TextStyle(fontSize: 14, color: Colors.blue, fontWeight: FontWeight.bold),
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