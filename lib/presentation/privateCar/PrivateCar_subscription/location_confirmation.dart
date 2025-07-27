// location_confirmation.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart'; // Ensure this import is correct

class LocationConfirmationContent extends StatelessWidget {
  final String pickUpAddress;
  final double pickUpLat; // Still keeping these in case they are used elsewhere in the data model
  final double pickUpLng; // Still keeping these in case they are used elsewhere in the data model
  final String dropOffAddress;
  final double dropOffLat; // Still keeping these in case they are used elsewhere in the data model
  final double dropOffLng; // Still keeping these in case they are used elsewhere in the data model
  final String pickUpTime;
  final String dropOffTime;
  final List<String> selectedDaysPerWeek;
  final VoidCallback onConfirm;
  final double totalSubscriptionFees; // New parameter for total fees

  const LocationConfirmationContent({
    Key? key,
    required this.pickUpAddress,
    required this.pickUpLat,
    required this.pickUpLng,
    required this.dropOffAddress,
    required this.dropOffLat,
    required this.dropOffLng,
    required this.pickUpTime,
    required this.dropOffTime,
    required this.selectedDaysPerWeek,
    required this.onConfirm,
    required this.totalSubscriptionFees, // Initialize new parameter
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 15.0),
        _buildSectionTitle('Destination'.tr()),
        _buildDestinationDashedText(pickUpAddress, dropOffAddress), // Updated destination section
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildSectionTitle('Selected_Days'.tr()),
        ...selectedDaysPerWeek.map((day) => _buildWeekDayItem(day)), // Use selectedDaysPerWeek here
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildSectionTitle('Scheduled_Ride'.tr()),
        _buildTimeDetailRow('Pick_Up_Time'.tr(), pickUpTime, Icons.circle_outlined),
        _buildTimeDetailRow('Drop_Off_Time'.tr(), dropOffTime, Icons.circle),
        const SizedBox(height: 25.0),
        _buildNoteSection(), // Add the Note section
        const SizedBox(height: 25.0),
        _buildTotalSubscriptionFees(totalSubscriptionFees), // Add total fees section
        const SizedBox(height: 40.0),
        _buildConfirmButton(context),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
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

  // Modified Destination section with dashed line and two addresses
  Widget _buildDestinationDashedText(String pickUpAddress, String dropOffAddress) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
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
                height: 40, // Height for the dashed line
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
                  'Pick_Up_Point'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                Text(
                  pickUpAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10), // Space between addresses
                Text(
                  'Drop_Off'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                Text(
                  dropOffAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // New widget to display each weekday with a check icon (copied from final_confirmation_content)
  Widget _buildWeekDayItem(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(Icons.check, size: 18, color: ColorManager.blue), // Check icon
          const SizedBox(width: 8),
          Text(
            day,
            style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Modified helper widget for time details with icons and right-aligned time (copied from final_confirmation_content)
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
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // Widget for the "Note!" section
  Widget _buildNoteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Note!'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '15_mins_Lorem_ipsum_dolor_sit_amet_mins_Lorem_ipsum_dolor_sit_amet_mins_Lorem_ipsum_dolor_sit_amet'.tr(), // Placeholder text
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  // Widget for "Total Subscription Fees"
  Widget _buildTotalSubscriptionFees(double fees) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Total_Subscription_Fees'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Text(
          '${fees.toStringAsFixed(2)} SAR',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: onConfirm,
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorManager.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child: Text(
          'Confirm'.tr(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// Custom Painter for the dashed line (copied from final_confirmation_content)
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