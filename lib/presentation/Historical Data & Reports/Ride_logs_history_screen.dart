import 'package:flutter/material.dart';

import '../resources/color_manager.dart';



class RideLogsHistoryScreen extends StatelessWidget {
  const RideLogsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
        title: Text(
          'Ride Logs History',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins', // Ensure Poppins for app bar title
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView( // Use SingleChildScrollView for scrollability
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 24.0),
              child: Text(
                'Lorem ipsum dolor sit amet mins Lorem .', // The descriptive text
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                  ColorManager.blue,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            // Filter and Search Section
            _buildFilterAndSearchBar(context),
            const SizedBox(height: 24.0),
            Text(
              'All Ride Logs History',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 16.0),

            // List of Ride Log Items
            _buildRideLogItem(
              context,
              planId: 'P.C. Plan # ID 12KH769U',
              date: 'June 11, 2025',
              time: '8:30 Am',
              pickupLocation: 'Lorem ipsum dolor sit amet Lorem ipsum dolora ipsu...',
              status: 'Completed',
              isCompleted: true,
            ),
            const SizedBox(height: 12.0),
            _buildRideLogItem(
              context,
              planId: 'P.C. Plan # ID 12KH769U',
              date: 'June 11, 2025',
              time: '8:30 Am',
              pickupLocation: 'Lorem ipsum dolor sit amet Lorem ipsum dolora ipsu...',
              status: 'Completed',
              isCompleted: true,
            ),
            const SizedBox(height: 12.0),
            _buildRideLogItem(
              context,
              planId: 'P.C. Plan # ID 12KH769U',
              date: 'June 11, 2025',
              time: '8:30 Am',
              pickupLocation: 'Lorem ipsum dolor sit amet Lorem ipsum dolora ipsu...',
              status: 'Cancelled',
              isCompleted: false, // Indicates cancelled status
            ),
            const SizedBox(height: 12.0),
            _buildRideLogItem(
              context,
              planId: 'P.C. Plan # ID 12KH769U',
              date: 'June 11, 2025',
              time: '8:30 Am',
              pickupLocation: 'Lorem ipsum dolor sit amet Lorem ipsum dolora ipsu...',
              status: 'Completed',
              isCompleted: true,
            ),
            // Add more _buildRideLogItem widgets as needed based on your data
          ],
        ),
      ),
      // If you intend to have a BottomNavigationBar for this screen itself,
      // uncomment and configure it here. Otherwise, it would be managed by a parent widget.
      // bottomNavigationBar: BottomNavigationBar(
      //   items: const <BottomNavigationBarItem>[
      //     BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      //     BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
      //     BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      //   ],
      //   currentIndex: 1, // Example: assuming this is the second tab
      //   selectedItemColor: Colors.blue,
      //   unselectedItemColor: Colors.grey,
      //   onTap: (index) { /* handle tap */ },
      //   backgroundColor: Colors.white,
      //   type: BottomNavigationBarType.fixed,
      // ),
    );
  }

  Widget _buildFilterAndSearchBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2, // Take 2 parts of the available space
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: Colors.white, // Background of the filter box
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: Colors.grey.withOpacity(0.3)), // Subtle border
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.filter_list, color: Colors.black54, size: 20), // Placeholder filter icon
                const SizedBox(width: 8.0),
                Text(
                  'Filter',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: 'Poppins',
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10.0), // Space between filter and search
        Expanded(
          flex: 5, // Take 5 parts of the available space
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: ColorManager.lightGrayBackground, // Light grey background for search
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: TextField(
              decoration: InputDecoration(
                icon: const Icon(Icons.search, color: Colors.grey),
                hintText: 'Search Logs',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: 'Poppins',
                  color: Colors.grey,
                ),
                border: InputBorder.none, // Remove default underline
                isDense: true, // Reduce vertical height
                contentPadding: EdgeInsets.zero, // Remove internal padding
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'Poppins',
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRideLogItem(
      BuildContext context, {
        required String planId,
        required String date,
        required String time,
        required String pickupLocation,
        required String status,
        required bool isCompleted,
      }) {
    Color statusColor = isCompleted ? ColorManager.blue : ColorManager.red;
    IconData statusIcon = isCompleted ? Icons.check_circle : Icons.cancel;
    Color containerColor = isCompleted ? Colors.white : ColorManager.red.withOpacity(0.1); // Light red for cancelled card

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                planId,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 18),
                  const SizedBox(width: 4.0),
                  Text(
                    status,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.grey),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date & Time',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      '$date $time',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'Poppins',
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20.0), // Space between Date & Time and Pick-Up Location
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pick-Up Location',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      pickupLocation,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'Poppins',
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
