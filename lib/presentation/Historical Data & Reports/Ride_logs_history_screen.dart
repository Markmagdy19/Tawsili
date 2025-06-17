import 'package:flutter/material.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import 'API_service_logs.dart';

class RideLogsHistoryScreen extends StatefulWidget {
  const RideLogsHistoryScreen({super.key});

  @override
  State<RideLogsHistoryScreen> createState() => _RideLogsHistoryScreenState();
}

class _RideLogsHistoryScreenState extends State<RideLogsHistoryScreen> {
  late Future<List<RideLog>> _rideLogsFuture; // Future to hold the API call result

  @override
  void initState() {
    super.initState();
    _rideLogsFuture = RideLogsApi().getRideLogs(); // Initialize the API call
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
          'Ride Logs History',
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
            onPressed: () {
Navigator.pushNamed(context, Routes.filterRoute) ;             print('Image button pressed');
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
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {

            return const Center(child: Text('No ride logs found.'));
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
                          planId: log.planId,
                          date: log.date,
                          time: log.time,
                          pickupLocation: log.pickupLocation,
                          status: log.status,
                          isCompleted: log.isCompleted,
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
        required String planId,
        required String date,
        required String time,
        required String pickupLocation,
        required String status,
        required bool isCompleted,
      }) {
    Color statusColor = isCompleted ? ColorManager.blue : ColorManager.red;
    IconData statusIcon = isCompleted ? Icons.check_circle : Icons.cancel;
    Color containerColor = isCompleted ? ColorManager.BlueNotification : ColorManager.redNotification;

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
      height: 153, // Set container height to 153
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
                  const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.black),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Expanded(
                child: Row( // Changed to Row to place Date & Time beside its title
                  children: [
                    Text(
                      'Date & Time',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(width: 120.0), // Space between title and value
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
            ],
          ),
          const SizedBox(height: 8.0), // Added SizedBox for vertical spacing
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pick-Up Location',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black,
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
