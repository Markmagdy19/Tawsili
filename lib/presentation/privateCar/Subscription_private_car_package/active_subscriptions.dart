import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tawsilii/presentation/privateCar/Subscription_private_car_package/subscription_details.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../API/api-service-time.dart';
import '../cancel-private-car-subscription/cancel subscription_screen.dart';

class ActivePrivateCarSubscription extends StatefulWidget {
  final String subscriptionTitle;
  final String subscriptionId;
  final String subscriptionCode;

  const ActivePrivateCarSubscription({
    super.key,
    required this.subscriptionTitle,
    required this.subscriptionId,
    required this.subscriptionCode,
  });

  @override
  State<ActivePrivateCarSubscription> createState() =>
      _ActivePrivateCarSubscriptionState();
}

class _ActivePrivateCarSubscriptionState
    extends State<ActivePrivateCarSubscription> {
  List<Map<String, dynamic>> _upcomingRides = [];
  bool _isLoading = true;

  late ApiServices _apiService;
  final DateTime _rescheduleDate = DateTime.now();
  DateTime _rescheduleTime = DateTime.now();
  List<String> _availableTimes = [];
  String _selectedRescheduleTime = '';

  @override
  void initState() {
    super.initState();
    _apiService = ApiServices(Dio());
    _fetchUpcomingRides();
    // _fetchAvailableTimes();
  }

  // Future<void> _fetchAvailableTimes() async {
  //   try {
  //     final times = await _apiService
  //         .fetchPrivRideDetails(widget.subscriptionCode);
  //     if (mounted) {
  //       setState(() {
  //         _availableTimes = times;
  //         if (times.isNotEmpty) {
  //           _selectedRescheduleTime = times.first;
  //         }
  //       });
  //     }
  //   } catch (e) {
  //     debugPrint('Error fetching available times: $e');
  //   }
  // }

  Future<void> _fetchUpcomingRides() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final rides =
      await _apiService.fetchPrivUpcomingRideTime(widget.subscriptionCode);
      if (mounted) {
        setState(() {
          _upcomingRides = rides;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _upcomingRides = [];
          _isLoading = false;
        });
      }
      debugPrint('Error fetching upcoming rides: $e');
    }
  }



  Future<void> _handleRescheduleRequest(String rideId) async {
    final DateTime finalRescheduleDateTime = DateTime(
      _rescheduleDate.year,
      _rescheduleDate.month,
      _rescheduleDate.day,
      _rescheduleTime.hour,
      _rescheduleTime.minute,
    );

    try {
      /// MODIFICATION: It now passes the rideId to the API service.
      await _apiService.rescheduleRide(
        rideId,
        finalRescheduleDateTime,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ride reschedule request submitted successfully.'),
            backgroundColor: Colors.green,
          ),
        );
        _fetchUpcomingRides();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reschedule ride: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                          'Private Car Service',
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
                  builder: (context) => PrivateCarSubscriptionDetailsScreen(
                    subscriptioncode: widget.subscriptionId,
                    subscriptionID: widget.subscriptionCode,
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
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _upcomingRides.isNotEmpty
                ? Column(
              children: _upcomingRides
                  .map((ride) => _buildUpcomingRideWidget(ride))
                  .toList(),
            )
                : const SizedBox.shrink(),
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
                        builder: (context) => CancellationScreen(
                          subscriptionId: widget.subscriptionCode,
                          subscriptionTitle: '${widget.subscriptionTitle} ',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(283, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'Cancel_My_Subscription'.tr(),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingRideWidget(Map<String, dynamic> ride) {
    /// MODIFICATION: Get the ride's specific ID from the ride data.
    /// The 'id' is an integer in the JSON, so we convert it to a String.
    final String rideId = ride['id'].toString();

    final scheduledTimeString = ride['scheduled_time'] as String?;
    String formattedTime = 'N/A';

    if (scheduledTimeString != null) {
      try {
        final parsedTime = DateTime.parse(scheduledTimeString);
        formattedTime = DateFormat('hh:mm a').format(parsedTime);
      } catch (e) {
        debugPrint("Error parsing date: $e");
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: Row(
            children: [
              Image.asset(
                'assets/images/png/car1.png',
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
                        text: 'Your_Upcoming'.tr(),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue,
                        ),
                      ),
                      TextSpan(
                        text: 'Ride'.tr(),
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
                formattedTime,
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
        ExpansionTile(
          leading: const Icon(
            Icons.access_time,
            color: Colors.black,
          ),
          title: Text('Reschedule_Your_Upcoming_Ride'.tr()),
          children: [
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: _rescheduleTime,
                onDateTimeChanged: (newTime) {
                  setState(() {
                    _rescheduleTime = newTime;
                  });
                },
                use24hFormat: false,
                minuteInterval: 1,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Center(
                child: ElevatedButton(
                  /// MODIFICATION: Pass the specific rideId to the handler function.
                  onPressed: () => _handleRescheduleRequest(rideId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.buttonDark,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(344, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'Request_Time_Change'.tr(),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ExpansionTile(
          leading: const Icon(Icons.remove_circle_outline, color: Colors.black),
          title: Text('Cancel_Your_Upcoming_Ride'.tr()),
          children: [
            const SizedBox(height: 10),
            Image.asset('assets/images/png/cancel.png', width: 35, height: 24),
            const SizedBox(height: 10),
            Text(
              'Are_you_sure_you_wish_to_cancel_your'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const Text(
              'Upcoming Ride?',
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
                      /// MODIFICATION: Pass the specific rideId to the cancel function.
                      final bool success =
                      await _apiService.cancelUpcomingRide(rideId);
                      if (mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Your upcoming ride has been successfully canceled.'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _fetchUpcomingRides();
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
                  child: Text('Yes'.tr(), style: const TextStyle(fontSize: 16)),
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
      ],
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