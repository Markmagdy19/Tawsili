import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/privateCar/Subscription_private_car_package/subscription_details.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../cancel-private-car-subscription/cancel subscription_screen.dart';
import 'api-service-time.dart';
import 'package:intl/intl.dart'; // Import for date formatting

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
      debugPrint('Error fetching time: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime adjustedDisplayDate = _rescheduleDate.add(const Duration(hours: 24));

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
        padding: const EdgeInsets.only(left: 16.0,top: 45,right: 20),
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
                  builder: (context) => PrivateCarSubscriptionDetailsScreen(subscriptioncode:widget.subscriptionId,),),

              )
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
              leading: const Icon(Icons.access_time),
              title:  Text('Reschedule_Your_Upcoming_Ride'.tr()),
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Icon(Icons.circle_outlined, size: 10, color: ColorManager.blue),
                      const SizedBox(width: 8),
                      Text(
                        "Adjusted_Ride_Time_Request".tr(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.blue,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left:50.0),
                        child: Text(
                          DateFormat('h:mm a').format(adjustedDisplayDate),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        debugPrint('Requesting time change to: $_rescheduleDate (original selection), Displaying: ${DateFormat('h:mm a').format(adjustedDisplayDate)}');

                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.buttonDark,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(344, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child:  Text(
                        'Request_Time_Change'.tr(),
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              leading: const Icon(Icons.remove_circle_outline,color: Colors.black),
              title:  Text('Cancel_Your_Upcoming_Ride'.tr()),
              children: [
                Column(
                  children: [
                  Image.asset('assets/images/png/cancel.png',width: 35,height: 24),
                    const SizedBox(height: 10),
                    Text(
                      'Are_you_sure_you_wish_to_cancel_your'.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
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
                            // Handle 'Yes' action for cancellation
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
                          child:  Text('Yes'.tr(), style: TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(width: 20),
                        OutlinedButton(
                          onPressed: () {
                            // Handle 'No' action for cancellation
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
                  ],
                ),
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
                        builder: (context) => CancellationScreen(
                          subscriptionId: '${widget.subscriptionId}',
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
                  child:  Text(
                    'Cancel_My_Subscription'.tr(),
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
              const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCupertinoDatePickerSection({
    required DateTime scheduledDate,
    required Function(DateTime) onDateChanged,
  })
  {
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
                mode: CupertinoDatePickerMode.time,
                onDateTimeChanged: onDateChanged,
                initialDateTime: scheduledDate,
                backgroundColor: ColorManager.BlueNotification,
              ),
              IgnorePointer(
                child: Center(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: ColorManager.semiTransparentWhite,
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