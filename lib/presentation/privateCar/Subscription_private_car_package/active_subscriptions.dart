import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Added for date and time formatting
import 'package:tawsilii/presentation/privateCar/Subscription_private_car_package/subscription_details.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../cancel-private-car-subscription/cancel subscription_screen.dart';
import 'api-service-time.dart';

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

class _ActivePrivateCarSubscriptionState extends State<ActivePrivateCarSubscription> {
  String _upcomingRideTime = 'Loading...';
  late ApiServices _apiService;
  DateTime _rescheduleDate = DateTime.now();
  List<String> _availableTimes = [];
  String _selectedRescheduleTime = '';

  @override
  void initState() {
    super.initState();
    _apiService = ApiServices();
    _fetchUpcomingRideTime();
    _fetchAvailableTimes();
  }

  Future<void> _fetchAvailableTimes() async {
    try {
      final times = await _apiService.fetchAvailableRescheduleTimes(
          widget.subscriptionId);
      setState(() {
        _availableTimes = times;
        if (times.isNotEmpty) {
          _selectedRescheduleTime = times.first;
        }
      });
    } catch (e) {
      debugPrint('Error fetching available times: $e');
      // You can add a Snackbar or other UI feedback here.
    }
  }

  Future<void> _fetchUpcomingRideTime() async {
    try {
      final time = await _apiService.fetchUpcomingRideTime(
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

  /// **LOGIC FIX:** This now correctly combines the selected date and time.
  Future<void> _handleRescheduleRequest() async {
    if (_selectedRescheduleTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an available time from the dropdown.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // 1. Get the date part from the date picker
      final DateTime selectedDate = _rescheduleDate;

      // 2. Parse the time string from the dropdown.
      // Assumes the time is in "h:mm a" format (e.g., "3:00 PM"). Adjust if your API provides a different format.
      final DateFormat timeFormat = DateFormat('h:mm a');
      final DateTime parsedTime = timeFormat.parse(_selectedRescheduleTime);

      // 3. Combine the date from the picker and the time from the dropdown
      final DateTime finalRescheduleDateTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        parsedTime.hour,
        parsedTime.minute,
      );

      // 4. Send the combined DateTime to the API
      await _apiService.rescheduleRide(
        widget.subscriptionId,
        finalRescheduleDateTime,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride reschedule request submitted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
      // Refresh the upcoming ride time to show the new value
      _fetchUpcomingRideTime();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to reschedule ride: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
                          'Active Subscriptions / ${widget
                              .subscriptionTitle} / ID: ${widget
                              .subscriptionId}',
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
              onTap: () =>
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PrivateCarSubscriptionDetailsScreen(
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
            ExpansionTile(
              leading: const Icon(Icons.access_time, color: Colors.black,),
              title: Text('Reschedule_Your_Upcoming_Ride'.tr()),
              children: [
                _buildCupertinoDatePickerSection(
                  onDateChanged: (date) {
                    setState(() {
                      _rescheduleDate = date;
                      // Optional: You could re-fetch available times when the date changes
                      // _fetchAvailableTimesForDate(date);
                    });
                  },
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DropdownButtonFormField<String>(
                    value: _selectedRescheduleTime.isNotEmpty
                        ? _selectedRescheduleTime
                        : null,
                    hint: const Text('Select an available time'),
                    items: _availableTimes.map((String time) {
                      return DropdownMenuItem<String>(
                        value: time,
                        child: Text(time),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedRescheduleTime = newValue!;
                      });
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: _handleRescheduleRequest,
                      // Use the corrected handler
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
              leading: const Icon(
                  Icons.remove_circle_outline, color: Colors.black),
              title: Text('Cancel_Your_Upcoming_Ride'.tr()),
              children: [
                const SizedBox(height: 10),
                Image.asset(
                    'assets/images/png/cancel.png', width: 35, height: 24),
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
                      onPressed: () {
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
                      child: Text(
                          'Yes'.tr(), style: const TextStyle(fontSize: 16)),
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
                        builder: (context) =>
                            CancellationScreen(
                              subscriptionId: widget.subscriptionId,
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
              const Icon(
                  Icons.arrow_forward_ios, size: 16.0, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCupertinoDatePickerSection({
    required ValueChanged<DateTime> onDateChanged,
  }) {
    // Use a single DateTime.now() value to ensure consistency
    final DateTime now = DateTime.now();

    return SizedBox(
      height: 180,
      child: CupertinoDatePicker(
        // Use `date` mode to select the day
        mode: CupertinoDatePickerMode.date,
        onDateTimeChanged: onDateChanged,
        // Set the initial date to the consistent 'now' value
        initialDateTime: now,
        // Use the same consistent 'now' value for the minimumDate
        minimumDate: now,
        backgroundColor: Colors.white,
      ),
    );
  }
}