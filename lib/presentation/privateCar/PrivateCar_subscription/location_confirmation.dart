import 'package:flutter/material.dart';

class LocationConfirmationContent extends StatelessWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final String pickUpTime;
  final String dropOffTime;
  // MODIFIED: The structure of selectedDaysPerWeek now expects a list of maps,
  // where each map contains a 'day' key, not 'week' and 'days'.
  final List<Map<String, String>> selectedDaysPerWeek;
  final VoidCallback? onConfirm;

  const LocationConfirmationContent({
    Key? key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.pickUpTime,
    required this.dropOffTime,
    required this.selectedDaysPerWeek,
    this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Destination'),
        _buildBulletText('Pick-Up: $pickUpAddress'),
        _buildBulletText('Drop-Off: $dropOffAddress'),
        const SizedBox(height: 20),
        _buildSectionTitle('Selected Days per Week'),
        // MODIFIED: Iterate over selectedDaysPerWeek to display individual days.
        // It now expects maps like {'day': 'MON'}.
        if (selectedDaysPerWeek.isNotEmpty)
          ...selectedDaysPerWeek.map((data) {
            // Ensure 'day' key exists and is not null before accessing
            final String? day = data['day'];
            if (day != null) {
              return _buildSelectedDayText(day);
            }
            return const SizedBox.shrink(); // Return an empty widget if 'day' is null
          }).toList()
        else
          _buildBulletText('No days selected.'), // Handle case with no days selected
        const SizedBox(height: 20),
        _buildSectionTitle('Scheduled Ride'),
        _buildBulletText('Pick-Up Time: $pickUpTime'),
        _buildBulletText('Drop-Off Time: $dropOffTime'),
        const SizedBox(height: 10),
        const Text(
          'Note:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'The driver will arrive after 15 mins',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 30),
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

  // NEW: Helper method to display a single selected day.
  Widget _buildSelectedDayText(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 16, color: Colors.green), // Changed icon for clarity
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              day,
              style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // Removed the old _buildWeekDaysSummary as it's no longer compatible with the new data structure.
  /*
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
  */

  Widget _buildConfirmButton(BuildContext context) {
    return Center(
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
        child: const Text(
          'Confirm',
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