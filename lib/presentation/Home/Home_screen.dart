import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/models/user.dart';
import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../School_bus/Active-subscriptions.dart';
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
import 'card_status_provider.dart'; // Ensure this import is present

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
      _HomeScreenContent(userProfileAsyncValue: userProfileAsyncValue),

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

enum PickDropOption { allNotAttending, pickUpNotAttending, dropOffNotAttending }

class _HomeScreenContent extends ConsumerStatefulWidget {
  final AsyncValue<User> userProfileAsyncValue;

  const _HomeScreenContent({super.key, required this.userProfileAsyncValue});

  @override
  ConsumerState<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends ConsumerState<_HomeScreenContent> {
  bool _showTawsiliOffer = true;

  // State variables for card expansion
  bool _isRideSectionExpanded = false;
  bool _isUpcomingSchoolBusExpanded = false;
  bool _isDriverOnWayExpanded = false;
  bool _isSchoolBusOnWayExpanded = false;


  final String _driverPhoneNumber = '01207169677';
  String? _selectedRescheduleTimeSlot;
  bool _showRescheduleSuccessMessage = false;

  final List<String> _availableTimeSlots = [
    '8:00 AM',
    '9:00 AM',
    '10:00 AM',
    '11:00 AM',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize the WebSocket connection when the widget is created
    // This will start listening for messages and updating the card type
    ref.read(homeCardProvider.notifier).connectWebSocket();

    // To display a specific card type immediately for testing or initial display,
    // uncomment one of the lines below. This will override any initial WebSocket
    // message if called after connectWebSocket().
    // Example: To show the upcoming private ride card:
    // ref.read(homeCardProvider.notifier).showUpcomingPrivateRide();
    // Or to show the driver on way card:
    // ref.read(homeCardProvider.notifier).showPrivateDriverOnWay();
  }

  void _showRescheduleBottomSheet(BuildContext context) {
    setState(() {
      _showRescheduleSuccessMessage = false;
      _selectedRescheduleTimeSlot = null; // Reset selection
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
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25.0),
                    ),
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
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        color: Colors.black,
                                        size: 20,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Reschedule Your Time Slot',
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
                                  Wrap(
                                    spacing: 10.0,
                                    runSpacing: 10.0,
                                    children:
                                    _availableTimeSlots.map((time) {
                                      bool isFullyBooked =
                                          time == '8:00 AM';
                                      return SizedBox(
                                        width: 85,
                                        height: 37,

                                        child: ChoiceChip(
                                          label: Text(time),
                                          selected:
                                          _selectedRescheduleTimeSlot ==
                                              time,
                                          selectedColor: ColorManager.blue,
                                          disabledColor: Colors.grey[300],
                                          labelStyle: TextStyle(
                                            color:
                                            _selectedRescheduleTimeSlot ==
                                                time
                                                ? Colors.white
                                                : isFullyBooked
                                                ? Colors.grey
                                                : ColorManager.blue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          backgroundColor: Colors.white,
                                          side: BorderSide(
                                            color:
                                            isFullyBooked
                                                ? Colors.blue
                                                : ColorManager.blue,
                                            width: 1,
                                          ),
                                          onSelected:
                                          isFullyBooked
                                              ? null
                                              : (bool selected) {
                                            modalSetState(() {
                                              _selectedRescheduleTimeSlot =
                                              selected
                                                  ? time
                                                  : null;
                                            });
                                          },
                                          showCheckmark:
                                          false, // HERE: Set showCheckmark to false
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  if (_availableTimeSlots.contains(
                                    '8:00 AM',
                                  )) // Example for "Fully Booked" text
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 4.0,
                                        top: 5.0,
                                      ),
                                      child: Text(
                                        'Fully Booked',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.circle_outlined,
                                            size: 8,
                                            color: Colors.blue,
                                          ),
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
                                        _selectedRescheduleTimeSlot ?? "",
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
                                      onPressed:
                                      _selectedRescheduleTimeSlot == null
                                          ? null
                                          : () {
                                        modalSetState(() {
                                          _showRescheduleSuccessMessage =
                                          true;
                                        });
                                        Future.delayed(
                                          const Duration(seconds: 2),
                                              () {
                                            Navigator.pop(context);
                                          },
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: ColorManager.darkGray,
                                        foregroundColor: Colors.white,
                                        minimumSize: Size(344, 60),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Request Time Change',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                    ),
                                  ),
                                  if (_showRescheduleSuccessMessage)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 20.0),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.check,
                                                color: Colors.blue,
                                                size: 20,
                                              ),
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
          },
        );
      },
    );
  }

  ///////////////////////////////////////////////////////////////////////////////

  void _showCancelRideBottomSheetConfirmation(BuildContext context, {
    required bool isSchoolBus,
  }) {
    // Modified
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter modalSetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.2,
              maxChildSize: 0.6,
              expand: false,
              builder: (_, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25.0),
                    ),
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
                                  Image.asset(
                                    'assets/images/png/cancel.png',
                                    width: 35,
                                    height: 24,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    isSchoolBus
                                        ? 'child Upcoming Pick-up is now \n Cancelled!'
                                        : 'Your Upcoming Ride is now \n Cancelled!',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),

                                  const SizedBox(height: 30),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Center(
                                        child: SizedBox(
                                          width: 132,
                                          height: 50,
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              // Made async
                                              debugPrint(
                                                'User confirmed cancellation.',
                                              );
                                              if (isSchoolBus) {
                                                // Conditional API call
                                                try {
                                                  await ApiService
                                                      .cancelSchoolBusRide();
                                                  // Handle success if needed (e.g., show a toast)
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'School bus ride cancelled successfully!',
                                                      ),
                                                    ),
                                                  );
                                                } catch (e) {
                                                  // Handle error if needed
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Failed to cancel school bus ride: $e',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                              Navigator.pushNamed(
                                                context,
                                                Routes.HomeRoute,
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.black87,
                                              foregroundColor: Colors.white,
                                              minimumSize: const Size(60, 50),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                BorderRadius.circular(10),
                                              ),
                                            ),
                                            child: const Text(
                                              'Done',
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      // OutlinedButton(
                                      //   onPressed: () {
                                      //     debugPrint('User cancelled cancellation.');
                                      //     Navigator.pop(context);
                                      //   },
                                      //   style: OutlinedButton.styleFrom(
                                      //     side: const BorderSide(color: Colors.black),
                                      //     foregroundColor: Colors.black,
                                      //     minimumSize: const Size(60, 50),
                                      //     shape: RoundedRectangleBorder(
                                      //       borderRadius: BorderRadius.circular(10),
                                      //     ),
                                      //   ),
                                      //   child: const Text('No', style: TextStyle(fontSize: 16)),
                                      // ),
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

  //////////////////////////////////////////////////////////////////////////
  void _showCancelRideBottomSheet(BuildContext context, {
    bool isSchoolBus = false,
  }) {
    // Modified
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter modalSetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.2,
              maxChildSize: 0.6,
              expand: false,
              builder: (_, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25.0),
                    ),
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
                                  Image.asset(
                                    'assets/images/png/cancel.png',
                                    width: 35,
                                    height: 24,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Are you sure you wish to cancel your',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    isSchoolBus ? 'child Upcoming pick-up' : 'Upcoming Ride?',
                                    style: TextStyle(
                                      fontSize: 16,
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
                                          debugPrint(
                                            'User confirmed cancellation.',
                                          );
                                          _showCancelRideBottomSheetConfirmation(
                                            context,
                                            isSchoolBus: isSchoolBus,
                                          ); // Pass isSchoolBus
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.black87,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(60, 50),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'Yes',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      OutlinedButton(
                                        onPressed: () {
                                          debugPrint(
                                            'User cancelled cancellation.',
                                          );
                                          Navigator.pop(context);
                                        },
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: Colors.black,
                                          ),
                                          foregroundColor: Colors.black,
                                          minimumSize: const Size(60, 50),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'No',
                                          style: TextStyle(fontSize: 16),
                                        ),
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

  void _showPickDropBottomSheet(BuildContext context) {
    PickDropOption? _selectedOption = PickDropOption.allNotAttending;
    bool _isSubmitted = false; // New state variable for submission status
    // A temporary child ID for demonstration. Replace with actual child ID.
    const String _dummyChildId = 'child123';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  // RadioListTile<PickDropOption>(
                  //   title: Text(
                  //     "Child not attending today's\nPick-Up & Drop-Off",
                  //     style: TextStyle(
                  //       color:
                  //       _selectedOption == PickDropOption.allNotAttending
                  //           ? Colors.blue
                  //           : Colors.black,
                  //       fontWeight: FontWeight.w500,
                  //     ),
                  //   ),
                  //   value: PickDropOption.allNotAttending,
                  //   groupValue: _selectedOption,
                  //   onChanged:
                  //   _isSubmitted
                  //       ? null
                  //       : (PickDropOption? value) {
                  //     setModalState(() {
                  //       _selectedOption = value;
                  //     });
                  //   },
                  //   activeColor: Colors.blue,
                  //   controlAffinity: ListTileControlAffinity.trailing,
                  // ),
                  RadioListTile<PickDropOption>(
                    title: Text(
                      "Child not attending Today's Pick-Up",
                      style: TextStyle(
                        color:
                        _selectedOption == PickDropOption.pickUpNotAttending
                            ? Colors.blue
                            : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: PickDropOption.pickUpNotAttending,
                    groupValue: _selectedOption,
                    onChanged:
                    _isSubmitted
                        ? null
                        : (PickDropOption? value) {
                      setModalState(() {
                        _selectedOption = value;
                      });
                    },
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                  RadioListTile<PickDropOption>(
                    title: Text(
                      "Child not attending Today's Drop-Off",
                      style: TextStyle(
                        color:
                        _selectedOption ==
                            PickDropOption.dropOffNotAttending
                            ? Colors.blue
                            : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: PickDropOption.dropOffNotAttending,
                    groupValue: _selectedOption,
                    onChanged:
                    _isSubmitted
                        ? null
                        : (PickDropOption? value) {
                      setModalState(() {
                        _selectedOption = value;
                      });
                    },
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: SizedBox(
                      width: 157,
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                        _isSubmitted
                            ? null
                            : () async {
                          // Made onPressed async
                          setModalState(() {
                            _isSubmitted = true;
                          });
                          print('Submitted option: $_selectedOption');

                          String absenceType = '';
                          switch (_selectedOption) {
                            case PickDropOption.allNotAttending:
                              absenceType = 'all';
                              break;
                            case PickDropOption.pickUpNotAttending:
                              absenceType = 'pickup';
                              break;
                            case PickDropOption.dropOffNotAttending:
                              absenceType = 'dropoff';
                              break;
                            default:
                              break;
                          }

                          if (absenceType.isNotEmpty) {
                            try {
                              final response =
                              await ApiService.recordChildAbsence(
                                absenceType,
                                _dummyChildId,
                              );
                              if (response['status'] == true) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      response['message'] ??
                                          'Absence recorded successfully!',
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      response['message'] ??
                                          'Failed to record absence.',
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Error recording absence: $e',
                                  ),
                                ),
                              );
                            }
                          }

                          Future.delayed(
                            const Duration(seconds: 2),
                                () {
                              Navigator.pop(context);
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          _isSubmitted
                              ? Colors.grey
                              : ColorManager.darkGray,
                          // Conditional background color
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: const Text(
                          'Submit',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Reduced space after button
                  Visibility(
                    visible: _isSubmitted, // Show only when submitted
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      // Padding above the message
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, color: Colors.blue, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Your child\'s attendance has been submitted.',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: _isSubmitted ? 10 : 30),
                  // Adjust bottom spacing based on visibility of message
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subscribedPackagesAsyncValue = ref.watch(subscribedPackagesProvider);
    final homeCardState = ref.watch(homeCardProvider); // Watch the new provider

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(widget.userProfileAsyncValue),
          const SizedBox(height: 20.0),

          // Simulate WebSocket events for demonstration
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              // children: [
              //   ElevatedButton(
              //     onPressed: () {
              //       ref.read(homeCardProvider.notifier).updateCardType({
              //         'type': 'UPCOMING_PRIVATE_RIDE',
              //       });
              //     },
              //     child: const Text('Show Upcoming Private Ride'),
              //   ),
              //   ElevatedButton(
              //     onPressed: () {
              //       ref.read(homeCardProvider.notifier).updateCardType({
              //         'type': 'UPCOMING_SCHOOL_BUS_RIDE',
              //       });
              //     },
              //     child: const Text('Show Upcoming School Bus Ride'),
              //   ),
              //   ElevatedButton(
              //     onPressed: () {
              //       ref.read(homeCardProvider.notifier).updateCardType({
              //         'type': 'PRIVATE_DRIVER_ON_WAY',
              //       });
              //     },
              //     child: const Text('Show Private Driver On Way'),
              //   ),
              //   ElevatedButton(
              //     onPressed: () {
              //       ref.read(homeCardProvider.notifier).updateCardType({
              //         'type': 'SCHOOL_BUS_ON_WAY',
              //       });
              //     },
              //     child: const Text('Show School Bus On Way'),
              //   ),
              //   ElevatedButton(
              //     onPressed: () {
              //       ref.read(homeCardProvider.notifier).updateCardType({
              //         'type': 'NO_ACTIVE_RIDE',
              //       });
              //     },
              //     child: const Text('Hide All Ride Cards'),
              //   ),
              // ],
            ),
          ),
          const SizedBox(height: 15.0),

          if (_showTawsiliOffer) // Tawsili Offer card remains
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: SizedBox(
                width: double.infinity,
                height: 150,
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
                          Text(
                            'Tawsili_Offers_you_a_list_of_services_for_your_convenience'
                                .tr(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'You_can_easily_Subscribe'
                                .tr(),
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorManager.darkGray,
                            ),
                          ),
                        ],
                      ),
                      // Modified Positioned widget based on language
                      Positioned(
                        bottom: 70,
                        // Check if the current locale is Arabic
                        left: context.locale.languageCode == 'ar' ? -6 : null,
                        right: context.locale.languageCode == 'ar' ? null : -6,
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
          const SizedBox(height: 15.0),

          // Conditionally render cards based on homeCardState.activeCard
          // REMOVE or COMMENT OUT the 'if' conditions here
          _buildRideSection(),
          const SizedBox(height: 10),

          _buildSchoolBusRideSection(),
          const SizedBox(height: 10),

          _buildDriverOnWaySection(),
          const SizedBox(height: 10),

          _buildSchoolBusOnWaySection(),

          const SizedBox(height: 30),
          _buildServicesSection(subscribedPackagesAsyncValue),
          const SizedBox(height: 200),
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
                builder:
                    (context) =>
                    GestureDetector(
                      onTap: () => Scaffold.of(context).openDrawer(),
                      child: Row(
                        children: [
                          userProfileAsyncValue.when(
                            data:
                                (user) =>
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.blue,
                                      width: 2.0,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 30,
                                    backgroundImage:
                                    user.profilePictureUrl != null &&
                                        user
                                            .profilePictureUrl!
                                            .isNotEmpty
                                        ? NetworkImage(
                                      user.profilePictureUrl!,
                                    )
                                        : const AssetImage(
                                      'assets/images/png/profile_pic.png',
                                    )
                                    as ImageProvider,
                                  ),
                                ),
                            loading:
                                () =>
                                Container(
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
                            error:
                                (err, stack) =>
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.blue,
                                      width: 5.0,
                                    ),
                                  ),
                                  child: const CircleAvatar(
                                    radius: 30,
                                    backgroundImage: AssetImage(
                                      'assets/images/png/profile_pic.png',
                                    ),
                                  ),
                                ),
                          ),
                          const SizedBox(width: 15.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello'.tr(),
                                style: TextStyle(
                                  fontSize: 25,
                                  color: Colors.black,
                                ),
                              ),
                              userProfileAsyncValue.when(
                                data:
                                    (user) =>
                                    Text(
                                      user.first_name ?? 'Mark Magdy',
                                      style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                loading:
                                    () =>
                                const Text(
                                  'Loading...',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                error:
                                    (err, stack) =>
                                const Text(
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

  // To manage the expansion state of each card, we'll introduce local state
  // for each card within its respective build method.
  Widget _buildSchoolBusRideSection() {
    return GestureDetector(
      onTap: () {
        // Toggle the local expansion state
        setState(() {
          _isUpcomingSchoolBusExpanded = !_isUpcomingSchoolBusExpanded;
        });
      },
      child: SizedBox(
        width: 418,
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
                        Image.asset(
                          'assets/images/png/smallBus.png',
                          color: ColorManager.blue,
                        ),
                        const SizedBox(width: 10),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Upcoming_Bus'.tr(),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: ColorManager.blue,
                                ),
                              ),
                              TextSpan(
                                text: 'Pick-up',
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
                          '6:45 AM',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.blue,
                          ),
                        ),
                        Icon(
                          _isUpcomingSchoolBusExpanded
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
              if (_isUpcomingSchoolBusExpanded)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery
                        .of(context)
                        .size
                        .height * 0.4,
                  ),
                  child: SingleChildScrollView(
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
                                _showPickDropBottomSheet(context);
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
                                'Manage',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () {
                                _showCancelRideBottomSheet(
                                  context,
                                  isSchoolBus: true,
                                ); // Pass isSchoolBus: true
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(126, 45),
                                side: const BorderSide(
                                  color: Color(0xFF9E9E9E),
                                ),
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

  Widget _buildRideSection() {
    return GestureDetector(
      onTap: () {
        // Toggle the local expansion state
        setState(() {
          _isRideSectionExpanded = !_isRideSectionExpanded;
        });
      },
      child: SizedBox(
        width: 418,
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
                        Image.asset(
                          'assets/images/png/car1.png',
                          color: ColorManager.blue,
                        ),
                        const SizedBox(width: 10),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Your_Upcoming'.tr(),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: ColorManager.blue,
                                ),
                              ),
                              TextSpan(
                                text: 'Ride'.tr(),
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
                          '8:00_AM'.tr(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.blue,
                          ),
                        ),
                        Icon(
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
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery
                        .of(context)
                        .size
                        .height * 0.4,
                  ),
                  child: SingleChildScrollView(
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
                              child:  Text(
                                'Reschedule'.tr(),
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () {
                                _showCancelRideBottomSheet(
                                  context,
                                ); // This will default to isSchoolBus: false
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(126, 45),
                                side: const BorderSide(
                                  color: Color(0xFF9E9E9E),
                                ),
                                foregroundColor: const Color(0xFF2C3E50),
                                backgroundColor: ColorManager.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child:  Text(
                                'Cancel'.tr(),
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
    return GestureDetector(
      onTap: () {
        // Toggle the local expansion state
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
                                text: 'Your_Driver'.tr(),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                  color: ColorManager.blue,
                                ),
                              ),
                              TextSpan(
                                text: 'is_on_his_way'.tr(),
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
                          '4_mins'.tr(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.blue,
                          ),
                        ),
                        Icon(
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
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery
                        .of(context)
                        .size
                        .height * 0.4,
                  ),
                  child: SingleChildScrollView(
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
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/png/bus.png',
                                            color: ColorManager.blue,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              margin:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                              ),
                                              child: DottedLine(
                                                dashLength: 4.0,
                                                dashGapLength: 2.0,
                                                lineThickness: 2.0,
                                                dashColor: ColorManager.black,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 1.0,
                                            ),
                                            child: Icon(
                                              Icons.circle_outlined,
                                              color: ColorManager.blue,
                                              size: 10,
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              margin:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                              ),
                                              child: DottedLine(
                                                dashLength: 4.0,
                                                dashGapLength: 2.0,
                                                lineThickness: 2.0,
                                                dashColor: ColorManager.black,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.circle,
                                            color: ColorManager.blue,
                                            size: 8,
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: 160.0,
                                          right: 20.0,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Pick-Up'.tr(),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: ColorManager.darkGray,
                                              ),
                                            ),
                                            Text(
                                              'Drop_Off'.tr(),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: ColorManager.darkGray,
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
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mohamed_Rezk'.tr(),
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
                                      color: ColorManager.darkGray,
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
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      Routes.TrackRoute,
                                    );
                                    debugPrint('Track Vehicle tapped');
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Image.asset(
                                        'assets/images/png/map-pin.png',
                                        color: ColorManager.blue,
                                        width: 18,
                                        height: 20,
                                      ),
                                      const SizedBox(width: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: ColorManager.blue,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Track_Vehicle'.tr(),
                                          style: TextStyle(
                                            color: ColorManager.blue,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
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
                                            builder:
                                                (context) =>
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
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Could not launch phone dialer.',
                                              ),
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
                                child: const Text(
                                  'Reschedule',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                onPressed: () {
                                  _showCancelRideBottomSheet(
                                    context,
                                  ); // This will default to isSchoolBus: false
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(126, 45),
                                  side: const BorderSide(
                                    color: Color(0xFF9E9E9E),
                                  ),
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
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSchoolBusOnWaySection() {
    return GestureDetector(
      onTap: () {
        // Toggle the local expansion state
        setState(() {
          _isSchoolBusOnWayExpanded = !_isSchoolBusOnWayExpanded;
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
                                text: 'School_Bus'.tr(),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                  color: ColorManager.blue,
                                ),
                              ),
                              TextSpan(
                                text: ' is_on_its_way'.tr(),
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
                        Icon(
                          _isSchoolBusOnWayExpanded // Use the new state variable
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
              if (_isSchoolBusOnWayExpanded) // Use the new state variable
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery
                        .of(context)
                        .size
                        .height * 0.4,
                  ),
                  child: SingleChildScrollView(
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
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/png/bus.png',
                                            color: ColorManager.blue,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              margin:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                              ),
                                              child: DottedLine(
                                                dashLength: 4.0,
                                                dashGapLength: 2.0,
                                                lineThickness: 2.0,
                                                dashColor: ColorManager.black,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 1.0,
                                            ),
                                            child: Icon(
                                              Icons.circle_outlined,
                                              color: ColorManager.blue,
                                              size: 10,
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              margin:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                              ),
                                              child: DottedLine(
                                                dashLength: 4.0,
                                                dashGapLength: 2.0,
                                                lineThickness: 2.0,
                                                dashColor: ColorManager.black,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.circle,
                                            color: ColorManager.blue,
                                            size: 8,
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.only(
                                          left: 160.0,
                                          right: 20.0,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Pick-Up',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: ColorManager.darkGray,
                                              ),
                                            ),
                                            Text(
                                              'Drop-Off',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: ColorManager.darkGray,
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
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  Text(
                                    'Silver BYD SUV', // Vehicle type
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w300,
                                      color: ColorManager.darkGray,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'ق ب ع 2847', // License plate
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
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      Routes.SchoolBusTrackRoute,
                                    ); // Assuming this route exists for bus tracking
                                    debugPrint('Track Bus Location tapped');
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Image.asset(
                                        'assets/images/png/map-pin.png',
                                        color: ColorManager.blue,
                                        width: 18,
                                        height: 20,
                                      ),
                                      const SizedBox(width: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: ColorManager.blue,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Track Bus Location', // Changed text
                                          style: TextStyle(
                                            color: ColorManager.blue,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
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
                                            builder:
                                                (context) =>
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
                                          path:
                                          _driverPhoneNumber, // Assuming the bus driver has a number
                                        );
                                        if (await canLaunchUrl(launchUri)) {
                                          await launchUrl(launchUri);
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Could not launch phone dialer.',
                                              ),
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
                          // Text(
                          //   'Wish to reschedule or Cancel this upcoming ride?',
                          //   style: TextStyle(
                          //     fontSize: 14,
                          //     color: Colors.grey[700],
                          //     fontWeight: FontWeight.w500,
                          //   ),
                          //   textAlign: TextAlign.center,
                          // ),
                          // const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: ElevatedButton(
                                  onPressed: () {
                                    _showCancelRideBottomSheet(
                                      context,
                                      isSchoolBus: true,
                                    );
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
                                    'Cancel',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),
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
          Text(
            'Tawsili_Services'.tr(),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15.0),
          _buildServiceCard(context,
            'Private_Car'.tr(),
            'Employees'.tr(),
            subscribedPackagesAsyncValue,
          ),
          const SizedBox(height: 15.0),
          _buildServiceCard(context, 'University_Bus'.tr(), 'Students'.tr(),
              subscribedPackagesAsyncValue),
          const SizedBox(height: 15.0),
          _buildServiceCard(context, 'School_Bus'.tr(), 'Students'.tr(),
              subscribedPackagesAsyncValue),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context,
      // Added context to the method signature
      String title,
      String subtitle,
      AsyncValue<int>? subscribedPackagesAsyncValue,) {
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
                    builder: (context) => const PrivateCarServiceScreen(),
                  ),
                );
              }
            },
            loading: () =>
                debugPrint('Loading subscription count, tap ignored.'),
            error: (err, stack) {
              debugPrint(
                'Error loading subscription count: $err. Redirecting...',
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivateSubscriptionScreen(),
                ),
              );
            },
          );
        } else if (title == 'University_Bus'.tr()) {
          subscribedPackagesAsyncValue?.when(
            data: (count) {
              if (count > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UniversitySubscriptionScreen(),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UniversityBusServiceScreen(),
                  ),
                );
              }
            },
            loading: () =>
                debugPrint('Loading subscription count, tap ignored.'),
            error: (err, stack) {
              debugPrint(
                'Error loading subscription count: $err. Redirecting...',
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UniversitySubscriptionScreen(),
                ),
              );
            },
          );
        } else if (title == 'School_Bus'.tr()) {
          subscribedPackagesAsyncValue?.when(
            data: (count) {
              if (count > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SchoolBusTrackingScreen(),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SchoolBusTrackingScreen(),
                  ),
                );
              }
            },
            loading: () =>
                debugPrint('Loading subscription count, tap ignored.'),
            error: (err, stack) {
              debugPrint(
                'Error loading subscription count: $err. Redirecting...',
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SchoolBusTrackingScreen(),
                ),
              );
            },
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
                if ((title == 'Private Car' ||
                    title == 'University_Bus'.tr() ||
                    title == 'School_Bus'.tr()) &&
                    subscribedPackagesAsyncValue != null)
                  subscribedPackagesAsyncValue.when(
                    data: (count) =>
                        Text(
                          '$count Active Subscriptions',
                          style: TextStyle(
                            fontSize: 14,
                            color: ColorManager.blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    loading: () =>
                        Text(
                          'Loading subscriptions...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                    error: (err, stack) =>
                    const Text(
                      'Error loading subscriptions',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  )
                else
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
    super.key,
    this.dashLength = 1.0,
    this.dashGapLength = 3.0,
    this.lineThickness = 1.0,
    this.dashColor = Colors.black,
  });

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
    final paint =
    Paint()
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