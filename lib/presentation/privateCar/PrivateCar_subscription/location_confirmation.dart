import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

// The custom callback type is good as is.
typedef LocationConfirmationCallback = void Function({
required String pickUpID,
required String dropOffID,
});

class LocationConfirmationContent extends StatelessWidget {
  final String pickUpAddress;
  final double pickUpLat;
  final double pickUpLng;
  final String dropOffAddress;
  final double dropOffLat;
  final double dropOffLng;
  final String pickUpTime;
  final String dropOffTime;
  final List<String> selectedDaysPerWeek;
  final String pickUpID; // <-- 1. Add this field
  final String dropOffID; // <-- 2. Add this field
  final LocationConfirmationCallback onConfirm;
  final double totalSubscriptionFees;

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
    required this.pickUpID, // <-- 3. Add to constructor
    required this.dropOffID, // <-- 4. Add to constructor
    required this.onConfirm,
    required this.totalSubscriptionFees,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15.0),
        _buildSectionTitle('Destination'.tr()),
        _buildDestinationDashedText(pickUpAddress, dropOffAddress),
        const Divider(
          height: 35,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: ColorManager.divider,
        ),
        _buildSectionTitle('Selected_Days'.tr()),
        ...selectedDaysPerWeek.map((day) => _buildWeekDayItem(day)),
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
        _buildNoteSection(),
        const SizedBox(height: 25.0),
        _buildTotalSubscriptionFees(totalSubscriptionFees),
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

  Widget _buildDestinationDashedText(String pickUpAddress, String dropOffAddress) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 5,),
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
                  'Pick_Up_Point'.tr(),
                  style:  TextStyle(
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
                const SizedBox(height: 10),
                Text(
                  'Drop_Off'.tr(),
                  style:  TextStyle(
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

  Widget _buildWeekDayItem(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(Icons.check, size: 18, color: ColorManager.blue),
          const SizedBox(width: 8),
          Text(
            day,
            style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: ColorManager.black,
            size: 10,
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

  Widget _buildNoteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Note!'.tr(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'The Driver will wait only 10 mins'.tr(),
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalSubscriptionFees(double fees) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Total_Subscription_Fees'.tr(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Text(
          '${fees.toStringAsFixed(2)} SAR',
          style: const TextStyle(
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
        onPressed: () {
          // Now, use the actual IDs passed to the widget
          onConfirm(pickUpID: pickUpID, dropOffID: dropOffID); // <-- 5. Use the real IDs
        },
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