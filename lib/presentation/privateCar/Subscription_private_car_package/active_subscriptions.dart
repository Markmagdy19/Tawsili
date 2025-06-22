import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import 'api-service-time.dart';

class ActivePrivateCarSubscription extends StatefulWidget {
  final String subscriptionTitle;
  final String subscriptionId;

  const ActivePrivateCarSubscription({
    super.key,
    required this.subscriptionTitle,
    required this.subscriptionId,
  });

  @override
  State<ActivePrivateCarSubscription> createState() =>
      _ActivePrivateCarSubscriptionState();
}

class _ActivePrivateCarSubscriptionState
    extends State<ActivePrivateCarSubscription> {
  String _upcomingRideTime = 'Loading...';
  late ApiServices _apiService;
  DateTime _rescheduleDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _apiService = ApiServices();
    _fetchUpcomingRideTime();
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
      print('--- API Fetch Error Details ---');
      print('Exception type: ${e.runtimeType}');
      print('Error message: $e');
      print('-------------------------------');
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
                            fontFamily: 'poppins',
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(
              iconPath: 'assets/images/png/Shape.png',
              iconColor: ColorManager.black,
              darkGrayText: 'Subscription',
              blackText: 'Details & Receipt',
              onTap: () {
                Navigator.pushNamed(context, Routes.detailsRoute);

              },
            ),
            Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              iconPath: 'assets/images/png/Shape.png',
              iconColor: ColorManager.black,
              darkGrayText: 'Submit',
              blackText: 'a Complaint',
              onTap: () {
                Navigator.pushNamed(context, Routes.complaintRoute);

                },
            ),
            Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Image.asset(
                  'assets/images/png/car1.png',
                  color: ColorManager.blue,
                  height: 32,
                  width: 25,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your Upcoming Ride',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorManager.blue,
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
            const SizedBox(height: 16),
            ExpansionTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Reschedule Your Upcoming Ride'),
              children: [
                buildCupertinoDatePickerSection(
                  scheduledDate: _rescheduleDate,
                  onDateChanged: (date) {
                    setState(() {
                      _rescheduleDate = date;
                    });
                  },
                ),
                const SizedBox(height: 20),
Text("Adjusted Ride Time Request",style: TextStyle(fontSize: 14,fontWeight: FontWeight.w700,color: ColorManager.blue,),)    ,            const SizedBox(height: 30),
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        print('Requesting time change to: $_rescheduleDate');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.darkGray,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(283, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
              leading: const Icon(Icons.remove_circle_outline),
              title: const Text('Cancel Your Upcoming Ride'),
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text('Options to cancel will appear here.'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.CancelRoute);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(283, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
        child: Row(
          children: [
            Image.asset(
              iconPath,
              width: 25.6,
              height: 33,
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
            const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.black),
          ],
        ),
      ),
    );
  }

  Widget buildCupertinoDatePickerSection({
    required DateTime scheduledDate,
    required Function(DateTime) onDateChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SizedBox(
        height: 180,
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
          ),
          child: Stack(
            children: [
              CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                onDateTimeChanged: onDateChanged,
                initialDateTime: scheduledDate,
                minimumDate: DateTime(2000),
                maximumDate: DateTime(2101),
                backgroundColor: ColorManager.white,
              ),
              IgnorePointer(
                child: Center(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: ColorManager.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
