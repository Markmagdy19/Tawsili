import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // Add this import
import 'package:url_launcher/url_launcher.dart';
import '../../domain/models/user.dart';
import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../chat/chat_driver/chat_driver_screen.dart';
import '../privateCar/PrivateCar_subscription/private_car.dart';
import '../privateCar/Subscription_private_car_package/subscription_screen.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart';
import '../support/support_screen.dart';
import '../university_bus/university_bus_active_subscription_screen.dart';
import '../university_bus/university_bus_subscription_screen.dart';
import 'Api_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  late List<Widget> _widgetOptions;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {

    final userProfileAsyncValue = ref.watch(userProfileProvider);

    _widgetOptions = <Widget>[
      _HomeScreenContent(
        userProfileAsyncValue: userProfileAsyncValue,
      ),
      const ProfileSideMenu(),
      const NotificationScreen(),
      const SupportPage(),
      const HistoricalDataScreen(),
    ];

    return Scaffold(
      backgroundColor: ColorManager.white,
      drawer: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: const ProfileSideMenu(),
      ),
      body: _widgetOptions[_selectedIndex],
      bottomNavigationBar: NavigationBottom(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
      extendBody: true,
    );
  }
}

class _HomeScreenContent extends ConsumerStatefulWidget {
  final AsyncValue<User> userProfileAsyncValue;

  const _HomeScreenContent({Key? key, required this.userProfileAsyncValue})
      : super(key: key);

  @override
  ConsumerState<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends ConsumerState<_HomeScreenContent> {
  bool _showTawsiliOffer = true;
  bool _isRideSectionExpanded = false;
  bool _isDriverOnWayExpanded = false;
  final String _driverPhoneNumber = '01207169677';


  DateTime _selectedRescheduleTime = DateTime.now();
  bool _showRescheduleSuccessMessage = false; // New state variable

  void _showRescheduleBottomSheet(BuildContext context) {
    // Reset the success message visibility when the bottom sheet is opened
    setState(() {
      _showRescheduleSuccessMessage = false;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter modalSetState) {
              return DraggableScrollableSheet(
                initialChildSize: 0.5,
                minChildSize: 0.3,
                maxChildSize: 0.9,
                expand: false,
                builder: (_, scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          child: Container(
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                        Expanded( // Wrap the ListView with Expanded
                          child: ListView(
                            controller: scrollController,
                            // shrinkWrap: true, // No longer strictly needed with Expanded, but harmless
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.access_time, color: Colors.black,size: 20,),
                                        SizedBox(width: 10),
                                        Text(
                                          'Reschedule Your Upcoming Ride',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: 'Poppins',
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 20),

                                    SizedBox(
                                      height: 150,
                                      child: Theme(
                                        data: ThemeData(

                                          textTheme: const TextTheme(
                                            headlineMedium: TextStyle(color: Colors.black),
                                            bodyLarge: TextStyle(color: Colors.black54),
                                          ),
                                        ),
                                        child: CupertinoDatePicker(
                                          mode: CupertinoDatePickerMode.time,
                                          initialDateTime: _selectedRescheduleTime,
                                          onDateTimeChanged: (DateTime newDateTime) {
                                            modalSetState(() { // Use modalSetState to update the inner state
                                              _selectedRescheduleTime = newDateTime;
                                            });
                                          },
                                          use24hFormat: false,
                                          minuteInterval: 1,
                                          backgroundColor: ColorManager.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.circle_outlined, size: 8, color: Colors.blue),
                                            SizedBox(width: 8),
                                            Text(
                                              'Adjusted Ride Time Request',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.w700,
                                                fontFamily: 'Poppins',
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          DateFormat('h:mm a').format(_selectedRescheduleTime),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 30),
                                    Center(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          // When the button is pressed, update the state
                                          // and then close the bottom sheet after a short delay
                                          modalSetState(() {
                                            _showRescheduleSuccessMessage = true;
                                          });
                                          Future.delayed(const Duration(seconds: 2), () {
                                            Navigator.pop(context); // Close the bottom sheet
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: ColorManager.darkGray,
                                          foregroundColor: Colors.white,
                                          minimumSize: Size(344, 60),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                        ),
                                        child: const Text(
                                          'Request Time Change',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                    ),
                                    if (_showRescheduleSuccessMessage) // Conditionally display the message
                                      Padding(
                                        padding: const EdgeInsets.only(top: 20.0),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.check, color: Colors.blue, size: 20),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Your Adjustment Request was sent to your driver.',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.blue,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 5),
                                            Text(
                                              'You\'ll be notified with the driver\'s decision shortly!',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w700,

                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }
        );
      },
    );
  }

  // New function to show the cancel ride bottom sheet
  void _showCancelRideBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter modalSetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.4, // Initial size of the sheet
              minChildSize: 0.2,     // Minimum size when dragged down
              maxChildSize: 0.6,     // Maximum size when dragged up
              expand: false,
              builder: (_, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Container(
                          width: 60,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(

                                children: [
                                  SizedBox(height: 35),
                                  Image.asset('assets/images/png/cancel.png',width: 35,height: 24),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Are you sure you wish to cancel your',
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
                                          Navigator.pop(context); // Close the bottom sheet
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
                                          // Handle 'No' action for cancellation
                                          debugPrint('User cancelled cancellation.');
                                          Navigator.pop(context); // Close the bottom sheet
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
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subscribedPackagesAsyncValue = ref.watch(subscribedPackagesProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(widget.userProfileAsyncValue),
          const SizedBox(height: 20.0), // Add spacing here

          // Moved _showTawsiliOffer here
          if (_showTawsiliOffer)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: SizedBox(
                width: double.infinity,
                height: 145,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ColorManager.lightBlue1,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tawsili Offers you\na list of services for your convenience!',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'You can easily Subscribe to a service or two, if you\'re\nboth an Employee and a Parent.',
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorManager.darkGray,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        bottom: 70,
                        right: -6,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.black),
                          onPressed: () {
                            setState(() {
                              _showTawsiliOffer = false;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 15.0), // Spacing after the offer

          // Section 1: Your Upcoming Ride
          _buildRideSection(),
          const SizedBox(height: 15.0), // Spacing between the two sections

          _buildDriverOnWaySection(),
          const SizedBox(height: 30),
          _buildServicesSection(subscribedPackagesAsyncValue),
        ],
      ),
    );
  }

  Widget _buildHeader(AsyncValue<User> userProfileAsyncValue) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Builder(
                builder: (context) => GestureDetector(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: Row(
                    children: [
                      userProfileAsyncValue.when(
                        data: (user) => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.blue,
                              width: 2.0,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundImage: user.profilePictureUrl != null &&
                                user.profilePictureUrl!.isNotEmpty
                                ? NetworkImage(user.profilePictureUrl!)
                                : const AssetImage(
                              'assets/images/png/profile_pic.png',
                            ) as ImageProvider,
                          ),
                        ),
                        loading: () => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.blue,
                              width: 2.0,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 30,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (err, stack) => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.blue,
                              width: 5.0,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 30,
                            backgroundImage:
                            AssetImage('assets/images/png/profile_pic.png'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hello,',
                            style: TextStyle(fontSize: 25, color: Colors.black),
                          ),
                          userProfileAsyncValue.when(
                            data: (user) => Text(
                              user.first_name ?? 'User Name',
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            loading: () => const Text(
                              'Loading...',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            error: (err, stack) => const Text(
                              'User Name',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Text(
                            'Online',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings, size: 30),
                onPressed: () {
                  Navigator.pushNamed(context, Routes.settingsRoute);
                },
              ),
            ],
          ),

        ],
      ),
    );
  }

  Widget _buildRideSection() {
    return GestureDetector( // Wrap with GestureDetector
      onTap: () {
        setState(() {
          _isRideSectionExpanded = !_isRideSectionExpanded;
        });
      },
      child: SizedBox(
        width: 418,
        // height: 79, // Removed fixed height to allow expansion
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/images/png/car1.png', color: ColorManager.blue),
                        const SizedBox(width: 10),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Your Upcoming ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: ColorManager.blue,
                                ),
                              ),
                              TextSpan(
                                text: 'Ride',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.normal,
                                  color: ColorManager.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          '8:00 AM',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.blue,
                          ),
                        ),
                        Icon( // This icon still works independently
                          _isRideSectionExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: Colors.black,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_isRideSectionExpanded)
                ConstrainedBox( // Added ConstrainedBox
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4, // Adjust as needed
                  ),
                  child: SingleChildScrollView( // Added SingleChildScrollView for inner scrolling
                    child: Column(
                      children: [
                        const Divider(
                          height: 50,
                          thickness: 1,
                          indent: 20,
                          endIndent: 20,
                          color: ColorManager.divider,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                _showRescheduleBottomSheet(context);
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(126, 45),
                                backgroundColor: ColorManager.darkGray,
                                foregroundColor: ColorManager.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: const Text(
                                'Reschedule',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () {
                                _showCancelRideBottomSheet(context);
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(126, 45),
                                side: const BorderSide(color: Color(0xFF9E9E9E)),
                                foregroundColor: const Color(0xFF2C3E50),
                                backgroundColor: ColorManager.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverOnWaySection() {
    return GestureDetector( // Wrap with GestureDetector
      onTap: () {
        setState(() {
          _isDriverOnWayExpanded = !_isDriverOnWayExpanded;
        });
      },
      child: SizedBox(
        width: double.infinity,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Your Driver ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                  color: ColorManager.blue,
                                ),
                              ),
                              TextSpan(
                                text: 'is on his way',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: ColorManager.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          '4 mins',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.blue,
                          ),
                        ),
                        Icon( // This icon still works independently
                          _isDriverOnWayExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: Colors.black,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_isDriverOnWayExpanded)
                ConstrainedBox( // Added ConstrainedBox
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4, // Adjust as needed
                  ),
                  child: SingleChildScrollView( // Added SingleChildScrollView for inner scrolling
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset('assets/images/png/bus.png', color: ColorManager.blue),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              margin: const EdgeInsets.symmetric(horizontal: 4),
                                              child: DottedLine(
                                                dashLength: 4.0,
                                                dashGapLength: 2.0,
                                                lineThickness: 2.0,
                                                dashColor: ColorManager.black,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(left:1.0),
                                            child: Icon(Icons.circle_outlined, color: ColorManager.blue, size: 10),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              margin: const EdgeInsets.symmetric(horizontal: 4),
                                              child: DottedLine(
                                                dashLength: 4.0,
                                                dashGapLength: 2.0,
                                                lineThickness: 2.0,
                                                dashColor: ColorManager.black,
                                              ),
                                            ),
                                          ),
                                          Icon(Icons.circle, color: ColorManager.blue, size: 8),
                                        ],
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.only(left: 160.0, right: 20.0),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Pick-Up', style: TextStyle(fontSize: 12, color: ColorManager.darkGray)),
                                            Text('Drop-Off', style: TextStyle(fontSize: 12, color: ColorManager.darkGray)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mohamed Rezk',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ColorManager.darkGray,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Silver BYD SUV',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w300,
                                        color: ColorManager.darkGray
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'ق ب ع 2847',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontFamily: 'ArabicFont',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child:GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(context, Routes.TrackRoute);
                                    debugPrint('Track Vehicle tapped');
                                  },
                                  child: Row( // Changed from Container to Row directly
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Image.asset('assets/images/png/map-pin.png', color: ColorManager.blue, width: 18, height: 20),
                                      const SizedBox(width: 5),
                                      Container( // Wrap the Text widget in a Container to apply the border
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(color: ColorManager.blue, width: 2,),
                                          ),
                                        ),
                                        child: Text(
                                          'Track Vehicle',
                                          style: TextStyle(color: ColorManager.blue, fontSize: 14, fontWeight: FontWeight.w600,),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  const SizedBox(width: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: Image.asset(
                                        'assets/images/png/chat.png',
                                        width: 42,
                                        height: 42,
                                        color: ColorManager.blue,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                            const ChatDriverScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: ColorManager.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: Image.asset(
                                        'assets/images/png/dial.png',
                                        width: 42,
                                        height: 42,
                                      ),
                                      onPressed: () async {
                                        final Uri launchUri = Uri(
                                          scheme: 'tel',
                                          path: _driverPhoneNumber,
                                        );
                                        if (await canLaunchUrl(launchUri)) {
                                          await launchUrl(launchUri);
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Could not launch phone dialer.'),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Divider(
                            height: 1,
                            thickness: 2,
                            color: ColorManager.divider,
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Wish to reschedule or Cancel this upcoming ride?',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  _showRescheduleBottomSheet(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(126, 45),
                                  backgroundColor: ColorManager.darkGray,
                                  foregroundColor: ColorManager.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: const Text('Reschedule', style: TextStyle(fontSize: 16)),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                onPressed: () {
                                  _showCancelRideBottomSheet(context);
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(126, 45),
                                  side: const BorderSide(color: Color(0xFF9E9E9E)),
                                  foregroundColor: const Color(0xFF2C3E50),
                                  backgroundColor: ColorManager.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                              ),
                            ],
                          ),
                        ],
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

  Widget _buildServicesSection(AsyncValue<int> subscribedPackagesAsyncValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tawsili Services',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15.0),
          _buildServiceCard(
              'Private Car', 'Employees', subscribedPackagesAsyncValue),
          const SizedBox(height: 15.0),
          _buildServiceCard('University Bus', 'Students', null),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
      String title,
      String subtitle,
      AsyncValue<int>? subscribedPackagesAsyncValue,
      ) {
    return GestureDetector(
      onTap: () {
        if (title == 'Private Car') {
          subscribedPackagesAsyncValue?.when(
            data: (count) {
              if (count > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PrivateSubscriptionScreen(),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PrivateCarServiceScreen(),
                  ),
                );
              }
            },
            loading: () =>
                debugPrint('Loading subscription count, tap ignored.'),
            error: (err, stack) {
              debugPrint(
                  'Error loading subscription count: $err. Redirecting...');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivateSubscriptionScreen(),
                ),
              );
            },
          );
        } else if (title == 'University Bus') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const UniversitySubscriptionScreen(),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ColorManager.black,
              ),
            ),
            Row(
              children: [
                if (title == 'Private Car' &&
                    subscribedPackagesAsyncValue != null)
                  subscribedPackagesAsyncValue.when(
                    data: (count) => Text(
                      '$count Active Subscriptions',
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorManager.blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    loading: () => Text(
                      'Loading subscriptions...',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    error: (err, stack) => Text(
                      'Error loading subscriptions',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  )
                else if (title == 'University Bus')
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: ColorManager.darkGray,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                const SizedBox(width: 5.0),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.black,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DottedLine extends StatelessWidget {
  final double dashLength;
  final double dashGapLength;
  final double lineThickness;
  final Color dashColor;

  const DottedLine({
    Key? key,
    this.dashLength = 1.0,
    this.dashGapLength = 3.0,
    this.lineThickness = 1.0,
    this.dashColor = Colors.black,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DottedLinePainter(
        dashLength: dashLength,
        dashGapLength: dashGapLength,
        lineThickness: lineThickness,
        dashColor: dashColor,
      ),
      child: Container(),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  final double dashLength;
  final double dashGapLength;
  final double lineThickness;
  final Color dashColor;

  _DottedLinePainter({
    required this.dashLength,
    required this.dashGapLength,
    required this.lineThickness,
    required this.dashColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dashColor
      ..strokeWidth = lineThickness
      ..style = PaintingStyle.stroke;

    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashLength, size.height / 2),
        paint,
      );
      startX += dashLength + dashGapLength;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}