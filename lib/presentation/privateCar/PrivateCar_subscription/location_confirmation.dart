import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../live_tracking/map.dart'; // Assuming DashedLinePainter is here
import '../../resources/color_manager.dart'; // Assuming ColorManager is here

class LocationConfirmationContent extends StatelessWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final String pickUpTime;
  final String dropOffTime;
  final List<Map<String, String>> selectedDaysPerWeek;
  final VoidCallback? onConfirm;

  const LocationConfirmationContent({
    super.key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.pickUpTime,
    required this.dropOffTime,
    required this.selectedDaysPerWeek,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Destination'.tr()),
        _buildPickUpDropOffAddresses(),
        Divider(
          height: 23,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.BlueNotification,
        ),

        _buildSectionTitle('Selected_Days'.tr()),
        if (selectedDaysPerWeek.isNotEmpty)
          ...selectedDaysPerWeek.map((data) {
            final String? day = data['day'];
            if (day != null) {
              return _buildSelectedDayText(day);
            }
            return const SizedBox.shrink(); // Return an empty widget if 'day' is null
          }).toList()
        else
          _buildBulletText('No_days_selected'.tr()), // Using a more appropriate bullet for this
        const SizedBox(height: 20),

        _buildSectionTitle('Scheduled_Ride'.tr()),
        _buildInfoText('Pick_Up_Time $pickUpTime'.tr()), // Using a new generic info text widget
        _buildInfoText('Drop_Off_Time $dropOffTime'.tr(), icon: Icons.circle,), // Using a new generic info text widget
        Divider( // Consider if this divider is still needed after the combined address widget
          height: 23,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.BlueNotification,
        ),

         Text(
          'Note'.tr(),
          style: TextStyle(
            fontSize: 14,
            color: ColorManager.darkGray,
          ),
        ),



        const SizedBox(height: 5),
        Text(
          'The_driver_will_arrive_after_15_mins'.tr(),
          style: TextStyle(fontSize: 13,   color: ColorManager.darkGray,),
        ),

        Divider( // Consider if this divider is still needed after the combined address widget
          height: 40,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.BlueNotification,
        ),

        _buildSummaryRow('Total Subscription Fees'.tr(), '400 SAR', Colors.black, isBold: true),

        Divider( // Consider if this divider is still needed after the combined address widget
          height: 40,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.BlueNotification,
        ),



        const SizedBox(height: 80),
        _buildConfirmButton(context),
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
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildPickUpDropOffAddresses() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 5),
              Icon(Icons.circle_outlined, color: ColorManager.black, size: 10),
              SizedBox(
                height: 50, // Adjust height as needed
                child: CustomPaint(painter: DashedLinePainter()),
              ),
              Icon(Icons.circle, color: ColorManager.black, size: 10),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pick-Up Section
                Text(
                  'Pick_Up'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pickUpAddress,
                  style: TextStyle(fontSize: 13, color: ColorManager.black),
                ),
                const SizedBox(height: 16), // Spacing between pick-up and drop-off

                // Drop-Off Section
                Text(
                  'Drop_off'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dropOffAddress,
                  style: TextStyle(fontSize: 13, color: ColorManager.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoText(String text, {IconData icon = Icons.circle_outlined}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 10,
            color: Colors.black,
          ),
          const SizedBox(width: 8), // Space between icon and text
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, color: Colors.black, size: 8), // Simple bullet
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDayText(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              day,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return Center(
      child: SizedBox(
        height: 60,
        width: 168,
        child: ElevatedButton(
          onPressed: () {
            print('Confirm button tapped in LocationConfirmation!');
            if (onConfirm != null) {
              onConfirm!();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
          ),
          child:  Text(
            'Confirm'.tr(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }





  Widget _buildSummaryRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            color: valueColor,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }








}