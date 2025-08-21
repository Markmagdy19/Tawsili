import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import 'API_service_logs.dart';
import 'dart:developer' as developer;

import 'ride_details.dart'; // For better logging than print()

class RideLogsHistoryScreen extends StatefulWidget {
  const RideLogsHistoryScreen({super.key});

  @override
  State<RideLogsHistoryScreen> createState() => _RideLogsHistoryScreenState();
}

class _RideLogsHistoryScreenState extends State<RideLogsHistoryScreen> {
  late Future<List<RideLog>> _rideLogsFuture; // Future to hold the API call result

  DateTime? _filterFromDate;
  DateTime? _filterToDate;
  String? _filterPeriod;
  String? _filterServiceType;


  @override
  void initState() {
    super.initState();
    _fetchRideLogs(); // Initial fetch without filters
  }

  void _fetchRideLogs() {
    setState(() {
      _rideLogsFuture = RideLogsApi().getRideLogs(
        dateFrom: _filterFromDate,
        dateTo: _filterToDate,
        period: _filterPeriod,
        serviceType: _filterServiceType,
      );
    });
  }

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
          'Ride_Logs_History'.tr(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins', // Ensure Poppins for app bar title
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Image.asset(
              'assets/images/png/Filter_big.png',
              width: 24,
              height: 24,
            ),
            onPressed: () async {
              // Navigate to filter screen and await results
              final Map<String, dynamic>? filterResult =
              await Navigator.pushNamed(context, Routes.filterRoute) as Map<String, dynamic>?;

              if (filterResult != null) {
                developer.log('Filter Result: $filterResult', name: 'RideLogsHistoryScreen'); // Log the result

                setState(() {
                  // Update filter parameters based on the result
                  _filterFromDate = filterResult['fromDate'] != null
                      ? DateTime.parse(filterResult['fromDate'])
                      : null;
                  _filterToDate = filterResult['toDate'] != null
                      ? DateTime.parse(filterResult['toDate'])
                      : null;
                  _filterPeriod = filterResult['period'];
                  _filterServiceType = filterResult['serviceType'];
                });
                _fetchRideLogs(); // Re-fetch logs with new filters
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<List<RideLog>>(
        future: _rideLogsFuture, // The future we are waiting for
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show a loading indicator while fetching data
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // Show an error message if something went wrong
            developer.log('Error fetching ride logs: ${snapshot.error}', error: snapshot.error, name: 'RideLogsHistoryScreen');
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No ride logs found with current filters.'));
          } else {
            // Data has been loaded successfully, display the list
            final List<RideLog> rideLogs = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 30.0, bottom: 24.0),
                  ),
                  const SizedBox(height: 24.0, width: 30),
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: Text(
                      'All Ride Logs History',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // List of Ride Log Items
                  ...rideLogs.map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Column(
                      children: [
                        _buildRideLogItem(
                          context,
                          log: log, // Pass the entire log object
                        ),
                        const SizedBox(height: 8.0), // Add SizedBox between containers
                      ],
                    ),
                  )).toList(),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildRideLogItem(
      BuildContext context, {
        required RideLog log,
      }) {
    Color statusColor = log.isCompleted ? ColorManager.blue : ColorManager.red;
    IconData statusIcon = log.isCompleted ? Icons.check_circle : Icons.cancel;
    Color containerColor = log.isCompleted ? ColorManager.BlueNotification : ColorManager.redNotification;

    // Corrected line to use the `rideDate` property from the RideLog object.
    // The previous code had a placeholder which was causing the error.
    String formattedDateTime = _getFormattedDateTime(log.date);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RideDetailsScreen(rideLog: log),
          ),
        );
      },
      child: Container(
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
        height: 153,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  log.planId,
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
                      log.status,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.black),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        'Date_Time'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.black,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const Spacer(),
                      Text(
                        // Use the safely formatted string here
                        formattedDateTime,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: 'Poppins',
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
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
                        'Pick_Up_Location'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.black,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        log.pickupLocation,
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
      ),
    );
  }

// Helper function to safely parse and format date and time
  String _getFormattedDateTime(String dateTimeString) {
    if (dateTimeString.isEmpty) {
      return 'N/A'; // Or any other placeholder
    }
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      // Format the date and time as needed. For example: "Aug 04, 2025 04:00 PM"
      String formattedDate = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      String formattedTime = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      return '$formattedDate $formattedTime';
    } catch (e) {
      developer.log('Error parsing date string: $dateTimeString, Error: $e', name: 'RideLogsHistoryScreen');
      return 'Invalid Date';
    }
  }
}