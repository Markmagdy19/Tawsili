import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import 'package:intl/intl.dart';

import '../cancel-subscription/cancel subscription_screen.dart';
import 'api_service.dart';
import 'uni-bus-subscription-details.dart';

class ActiveUniversityBusSubscription extends StatefulWidget {
  final String subscriptionTitle;
  final String subscriptionId;
  final String subscriptionCode;

  const ActiveUniversityBusSubscription({
    super.key,
    required this.subscriptionTitle,
    required this.subscriptionId,
    required this.subscriptionCode,
  });

  @override
  State<ActiveUniversityBusSubscription> createState() =>
      _ActiveUniversityBusSubscriptionState();
}

class _ActiveUniversityBusSubscriptionState
    extends State<ActiveUniversityBusSubscription> {
  String _upcomingRideTime = 'Loading...';
  late ApiServicesUniBus _apiService;
  DateTime _rescheduleDate = DateTime.now();


  @override
  void initState() {
    super.initState();
    _apiService = ApiServicesUniBus();
    _fetchUpcomingRideTime();
  }

  /// Handles the process of calling the API to reschedule using the selected CupertinoDatePicker time.
  Future<void> _handleRescheduleRequest(String rideId) async {
    // The new time is already stored in the _rescheduleDate state variable.
    // We just need to format it for the API.
    final formattedTime = DateFormat('HH:mm:ss').format(_rescheduleDate);

    try {
      await _apiService.rescheduleRide(rideId, formattedTime);
      // Refresh ride details from the server
      await _fetchUpcomingRideTime();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Ride rescheduled successfully!'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to reschedule ride: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }



  Future<void> fetchUniUpcomingRideTime() async {
    try {
      final time = await _apiService.fetchUniUpcomingRideTime(
        widget.subscriptionId,
      );
      setState(() {
        _upcomingRideTime = time;
      });
    } catch (e) {
      setState(() {
        _upcomingRideTime = 'Error: Failed to load time.';
      });
      debugPrint('Error fetching time: $e');
    }
  }








  Future<void> _fetchUpcomingRideTime() async {
    try {
      final time = await _apiService.fetchUpcomingRideTime(
        widget.subscriptionCode,
        widget.subscriptionId,
      );
      setState(() {
        _upcomingRideTime = time;
      });
    } catch (e) {
      setState(() {
        _upcomingRideTime = 'Error: Failed to load time.';
      });
      debugPrint('Error fetching time: $e');
    }
  }

  /// Creates a time picker section.
  Widget _buildCupertinoDatePickerSection({
    required DateTime scheduledDate,
    required ValueChanged<DateTime> onDateChanged,
  }) {
    // This function creates the time picker widget.
    return SizedBox(
      height: 200, // Give the picker enough space to display
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: scheduledDate,
        onDateTimeChanged: onDateChanged,
        use24hFormat: false,
        minuteInterval: 1,
        // Using a very light background color for better UI
        backgroundColor: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // FIX: The display date should directly reflect the selected reschedule date,
    // not add 24 hours.
    final DateTime adjustedDisplayDate = _rescheduleDate;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 40),
        child: AppBar(
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'University Bus Service',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: ColorManager.darkGray,
                          ),
                        ),
                        Text(
                          'Active Subscriptions / ${widget.subscriptionTitle} / ID: ${widget.subscriptionId}',
                          style: TextStyle(
                            fontSize: 14,
                            color: ColorManager.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      // FIX: The main body now contains all widgets in a single scrollable column.
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16.0, top: 45, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(
              iconPath: 'assets/images/png/Shape.png',
              iconColor: ColorManager.black,
              darkGrayText: 'Subscription',
              blackText: 'Details & Receipt',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UniBusSubscriptionDetailsScreen(
                    subscriptionId: widget.subscriptionId,
                  ),
                ),
              ),
            ),
            Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildInfoRow(
              iconPath: 'assets/images/png/file-dislike.png',
              iconColor: ColorManager.black,
              darkGrayText: 'Submit',
              blackText: 'a Complaint',
              onTap: () => Navigator.pushNamed(context, Routes.complaintRoute),
            ),
            Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/png/bus.png',
                    color: ColorManager.blue,
                    height: 37,
                    width: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Your Upcoming ',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: ColorManager.blue,
                            ),
                          ),
                          TextSpan(
                            text: 'Ride',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: ColorManager.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    _upcomingRideTime,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorManager.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // FIX: This ExpansionTile is now correctly placed within the Column.
            ExpansionTile(
              leading: const Icon(Icons.access_time, color: Colors.black),
              title: const Text('Reschedule Your Upcoming Ride'),
              children: [
                _buildCupertinoDatePickerSection(
                  scheduledDate: _rescheduleDate,
                  onDateChanged: (date) {
                    setState(() {
                      _rescheduleDate = date;
                    });
                  },
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Icon(Icons.circle_outlined,
                          size: 10, color: ColorManager.blue),
                       SizedBox(width: 8),
                       Text(
                        "Adjusted Ride Time Request",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.blue,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('h:mm a').format(adjustedDisplayDate),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () => _handleRescheduleRequest(widget.subscriptionId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.buttonDark,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(344, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Request Time Change',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              leading: const Icon(Icons.remove_circle_outline, color: Colors.black),
              title: const Text('Cancel Your Upcoming Ride'),
              children: [
                const SizedBox(height: 10),
                Image.asset('assets/images/png/cancel.png', width: 35, height: 24),
                const SizedBox(height: 10),
                const Text(
                  'Are you sure you wish to cancel your\nUpcoming Ride?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          final bool success = await _apiService.cancelUniBusUpcomingRide(widget.subscriptionId);
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Your upcoming ride has been successfully canceled.'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            fetchUniUpcomingRideTime();
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to cancel ride: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                        debugPrint('User confirmed cancellation.');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(60, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Yes', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 20),
                    OutlinedButton(
                      onPressed: () {
                        debugPrint('User cancelled cancellation.');
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.black),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(60, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('No', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
            Divider(
              height: 35,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            const SizedBox(height: 150),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UniBusCancellationScreen(
                          subscriptionId: widget.subscriptionId,
                          subscriptionTitle: '${widget.subscriptionTitle} ',
                        ),
                      ),
                    );                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(283, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Cancel My Subscription',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String iconPath,
    required Color iconColor,
    required String darkGrayText,
    required String blackText,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: Row(
            children: [
              Image.asset(
                iconPath,
                width: 40.0,
                height: 40,
                color: iconColor,
              ),
              const SizedBox(width: 8),
              Text(
                darkGrayText,
                style: TextStyle(
                  color: ColorManager.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                blackText,
                style: TextStyle(
                  color: ColorManager.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios,
                  size: 16.0, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}