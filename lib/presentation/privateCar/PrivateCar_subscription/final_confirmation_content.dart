import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../resources/color_manager.dart';
import '../API/API_service.dart';
import '../Subscription_private_car_package/models.dart';


class FinalConfirmationContent extends StatefulWidget {
  final String subscriptionId;
  final VoidCallback onDone;

  const FinalConfirmationContent({
    super.key,
    required this.subscriptionId,
    required this.onDone,
  });

  @override
  _FinalConfirmationContentState createState() => _FinalConfirmationContentState();
}

class _FinalConfirmationContentState extends State<FinalConfirmationContent> {
  late Future<Subscription> _subscriptionFuture;
  final ApiServiceDetails _apiService = ApiServiceDetails();

  @override
  void initState() {
    super.initState();
    // Correctly calling the method from the ApiService instance
    _subscriptionFuture = _apiService.getSubscriptionDetails(widget.subscriptionId);
  }

  // Helper function to format date strings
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
    return FutureBuilder<Subscription>(
      future: _subscriptionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (snapshot.hasData) {
          final subscription = snapshot.data!;
          // Determine pick-up and drop-off addresses/times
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
                  // Corrected code to handle null dates
                  subscription.subscriptionDate != null ? _formatDate(subscription.subscriptionDate!) : 'N/A',
                  subscription.subscriptionRenewalDate != null ? _formatDate(subscription.subscriptionRenewalDate!) : 'N/A',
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
                _buildScheduledRideSection(
                  pickUpTime,
                  dropOffTime,
                ),
                const SizedBox(height: 20),
                _buildSubscriptionPaidAmountSection(
                  '${subscription.total.toStringAsFixed(2)} SAR',
                  'By Card', // This should likely come from the subscription data as well
                ),
                const SizedBox(height: 40),
                _buildDoneButton(),
              ],
            ),
          );
        } else {
          return const Center(child: Text('No subscription details found.'));
        }
      },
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
                  text: 'Your_Payment_for_Private_Car_Monthly_Subscription_is_now_still_Pending'.tr(),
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
                  'Your_Subscription'.tr(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: ColorManager.black,
                  ),
                ),
                Text( // Moved this text inside the Column
                  'Details_Receipt'.tr(),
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
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        Text('Private_Car_Service'.tr(),style: TextStyle(color: ColorManager.darkGray,fontSize: 16,fontWeight: FontWeight.w700),),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 0,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildDetailRow('Subscription_ID_No'.tr(), subscriptionId, Colors.black, isBold: true),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 0,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildDetailRow('Subscription_Date'.tr(), subscriptionDate, Colors.black, isBold: true),
        SizedBox(height: 8,),
        _buildDetailRow('Renewal_Date'.tr(), renewalDate, Colors.grey,),
      ],
    );
  }

  Widget _buildSubscriptionPlanDetailsSection(String pickUpAddress, String dropOffAddress, List<String> selectedDays) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subscription_Plan_Details'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),
        _buildSectionTitle('Destination'.tr()),
        _buildDashedText(pickUpAddress, dropOffAddress),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildSectionTitle('Selected_Days'.tr()),
        ...selectedDays.map((day) => _buildWeekDayItem(day)),
      ],
    );
  }

  Widget _buildScheduledRideSection(String pickUpTime, String dropOffTime) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Scheduled_Ride'.tr()),
        _buildTimeDetailRow('Pick_Up_Time'.tr(), pickUpTime, Icons.circle_outlined),
        _buildTimeDetailRow('Drop_Off_Time'.tr(), dropOffTime, Icons.circle),
      ],
    );
  }

  Widget _buildSubscriptionPaidAmountSection(String paidAmount, String paymentMethod) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow('Subscription_Paid_Amount'.tr(), paidAmount, Colors.blue, isBold: true),
        const SizedBox(height: 5),
        _buildDetailRow('Payment_Method'.tr(), paymentMethod, ColorManager.darkGray),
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
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              color: ColorManager.black,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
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

  Widget _buildDashedText(String pickUpAddress, String dropOffAddress) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child:
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              SizedBox(height: 5,),
              Icon(
                Icons.circle_outlined,
                color: ColorManager.black,
                size: 10,
              ),
              SizedBox(
                height: 40,
                // This CustomPaint relies on a DashedLinePainter class
                // which was not provided. Ensure you have this class defined
                // in your project.
                // child: CustomPaint(
                //   painter: DashedLinePainter(),
                // ),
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
                  'Pick_Up'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color:ColorManager.black,
                  ),
                ),
                Text(
                  pickUpAddress,
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Drop_off'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color:ColorManager.black,
                  ),
                ),
                Text(
                  dropOffAddress,
                  style: TextStyle(
                    fontSize: 12,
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

  // New widget to display each weekday with a check icon
  Widget _buildWeekDayItem(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(Icons.check, size: 18, color: ColorManager.black), // Check icon
          const SizedBox(width: 8),
          Text(
            day,
            style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Modified helper widget for time details with icons and right-aligned time
  Widget _buildTimeDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: ColorManager.black,
            size: 10, // Adjust size as needed
          ),
          const SizedBox(width: 8),
          Text(
            label, // The label stays on the left
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.normal,
            ),
          ),
          const Spacer(), // This pushes the next widget to the end
          Text(
            value, // The time value is pushed to the right
            style:  TextStyle(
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
        onPressed: widget.onDone,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child:  Text(
          'Done'.tr(),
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