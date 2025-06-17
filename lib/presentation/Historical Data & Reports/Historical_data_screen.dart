import "package:flutter/material.dart";

import "../resources/color_manager.dart";
import "Ride_logs_history_screen.dart";


class HistoricalDataScreen extends StatelessWidget {
  const HistoricalDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Changed background color to white
      appBar: AppBar(
    leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
    // Handle back button press
    Navigator.pop(context);
    },
    ),
    title: Text(
    'Historical Data & Reports',
    style: Theme.of(context).textTheme.titleLarge?.copyWith(
    fontWeight: FontWeight.bold,
    ),
    ),
    centerTitle: false,
    backgroundColor: Colors.white, // AppBar background also white for consistency
    elevation: 0, // No shadow for the app bar
    ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 24.0),
              child: Center(
                child: Text(
                  'this the Historical Data .',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ColorManager.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            _buildHistoryListItem(
              context,
              iconWidget: Image.asset(
                "assets/images/png/car1.png", // <--- REPLACE WITH YOUR ACTUAL IMAGE PATH
                width: 24.0,
                height: 24.0,
                color: Colors.black,
              ),
              boldText: 'Ride',
              normalText: ' Logs History',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RideLogsHistoryScreen(),
                  ),
                );
              },
            ),
            const Divider(
              height: 32,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildHistoryListItem(
              context,
              iconWidget: Image.asset(
                "assets/images/png/historie.png",
                width: 24.0,
                height: 24.0,
                color: Colors.black,
              ),
              boldText: 'Subscription',
              normalText: ' History',
              onTap: () {
                // Handle tap for Subscription History
                print('Subscription History tapped');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryListItem(
      BuildContext context, {
        required Widget iconWidget,
        required String boldText,
        required String normalText,
        required VoidCallback onTap,
      }) {
    final TextStyle? baseStyle = Theme.of(context).textTheme.titleMedium;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          // boxShadow: [
          //   BoxShadow(
          //     color: Colors.grey.withOpacity(0.1),
          //     spreadRadius: 1,
          //     blurRadius: 5,
          //     offset: const Offset(0, 3),
          //   ),
          // ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: iconWidget,
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: boldText,
                      style: baseStyle?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: normalText,
                      style: baseStyle?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.black),
          ],
        ),
      ),
    );
  }
}
