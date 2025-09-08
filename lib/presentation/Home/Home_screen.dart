import 'dart:ui';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/models/user.dart' as user_model;
import '../Authentication/Login/auth_service-login.dart';
import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../School_bus/Active-subscriptions.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../base/dotted-line.dart';
import '../chat/chat_driver/chat_driver_screen.dart';
import '../complaint/support/support_screen.dart';
import '../privateCar/PrivateCar_subscription/private_car.dart';
import '../privateCar/Subscription_private_car_package/subscription_screen.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import '../university_bus/university_bus_active_subscription_screen.dart';
import '../university_bus/university_bus_subscription_screen.dart';
import 'Api_service.dart';
import 'card-model.dart';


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


  Future<void> _refreshData() async {
    ref.refresh(upcomingRidesProvider);
    ref.refresh(userProfileProvider);
  }





  @override
  Widget build(BuildContext context) {
    final userProfileAsyncValue = ref.watch(userProfileProvider);

    _widgetOptions = <Widget>[

      RefreshIndicator(
        onRefresh: _refreshData,
        child: _HomeScreenContent(userProfileAsyncValue: userProfileAsyncValue),
      ),
      const ProfileSideMenu(),
      const NotificationScreen(),
      const SupportPage(),
      const HistoricalDataScreen(),
    ];


    return Scaffold(
      backgroundColor: ColorManager.white,
      drawer: SizedBox(
        width: MediaQuery.of(context).size.width * 1, // Responsive drawer width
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
  final AsyncValue<user_model.User> userProfileAsyncValue;

  const _HomeScreenContent({super.key, required this.userProfileAsyncValue});

  @override
  ConsumerState<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends ConsumerState<_HomeScreenContent> {
  bool _showTawsiliOffer = true;
  final ApiService _apiService = ApiService();


  bool _isRidePrivSectionExpanded = false;
  bool _isRideUniSectionExpanded = false;
  bool _isPrivRideStartedExpanded = false;


  bool BusExpanded = false;
  bool _isUpcomingSchoolBusExpanded = false;
  bool _isSchoolBusStartedExpanded = false;
  bool _isUniBusStarted = false;
  bool _isPrivDriverOnWayExpanded = false;

  bool _isUniDriverOnWayExpanded = false;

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
    ref.refresh(userProfileProvider.future);
    ref.read(upcomingRidesProvider.future);
    // ref.read(homeCardProvider.notifier).connectWebSocket();
  }

  String _formatTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('h:mm a').format(dateTime); // e.g., "6:45 AM"
    } catch (e) {
      return 'Invalid Time';
    }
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
                                      const Icon(
                                        Icons.access_time,
                                        color: Colors.black,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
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
                                  const SizedBox(height: 20),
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
                                          showCheckmark: false,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  if (_availableTimeSlots.contains('8:00 AM'))
                                    const Padding(
                                      padding: EdgeInsets.only(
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
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Row(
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
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 30),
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
                                        minimumSize: Size(
                                          MediaQuery.of(context).size.width *
                                              0.9,
                                          60,
                                        ),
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
                                          const Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.check,
                                                color: Colors.blue,
                                                size: 20,
                                              ),
                                              SizedBox(width: 8),
                                              Flexible(
                                                child: Text(
                                                  'Your Adjustment Request was sent to your driver.',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.blue,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          const Text(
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
  void _showCancelRideBottomSheetConfirmation(
      BuildContext context, {
        required bool isSchoolBus,
      }) {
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
                                  const SizedBox(height: 35),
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
                                    style: const TextStyle(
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
                                              debugPrint('User confirmed cancellation.');
                                              if (isSchoolBus) {

                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text('Ride cancellation confirmed.'),
                                                  ),
                                                );
                                              }
                                              Navigator.pop(context);
                                              Navigator.pop(context);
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

  void _showCancelRideBottomSheet(
      BuildContext context, {
        bool isSchoolBus = false,
      }) {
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
                                  const SizedBox(height: 35),
                                  Image.asset(
                                    'assets/images/png/cancel.png',
                                    width: 35,
                                    height: 24,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Are you sure you wish to cancel your',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    isSchoolBus
                                        ? 'child Upcoming pick-up'
                                        : 'Upcoming Ride?',
                                    style: const TextStyle(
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
                                          );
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
    bool _isSubmitted = false;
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
                              final response = await _apiService
                                  .recordChildAbsence(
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
                  Visibility(
                    visible: _isSubmitted,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Your child\'s attendance has been submitted.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: _isSubmitted ? 10 : 30),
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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final upcomingRidesAsync = ref.watch(upcomingRidesProvider);
    final ui.TextDirection currentDirection = Directionality.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.02),
            _buildHeader(widget.userProfileAsyncValue),
            SizedBox(height: screenHeight * 0.02),

            if (_showTawsiliOffer)
              Container(
                width: double.infinity,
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
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'You_can_easily_Subscribe'.tr(),
                          style: TextStyle(
                            fontSize: 13,
                            color: ColorManager.darkGray,
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      top: -10,
                      left: currentDirection == ui.TextDirection.rtl ? -10 : null,
                      right: currentDirection == ui.TextDirection.ltr ? -10 : null,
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
            SizedBox(height: screenHeight * 0.02),

            upcomingRidesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text('Failed to load rides: $err'),
              ),
              data: (rides) {
                if (rides.isEmpty) {
                  return Center(
                    child: Text(
                      'No_Upcoming_Rides'.tr(),
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rides.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: screenHeight * 0.01),
                  itemBuilder: (context, index) {
                    final ride = rides[index];
                    return _buildRideCard(ride);
                  },
                );
              },
            ),

            SizedBox(height: screenHeight * 0.03),

            _buildServicesSection(widget.userProfileAsyncValue),
            SizedBox(height: screenHeight * 0.1),
            SizedBox(height:70)
          ],
        ),
      ),
    );
  }


  Widget _buildRideCard(Ride ride) {
    switch (ride.status) {
      case 'on_the_way':
        return _buildDriverOnWaySection(ride);
      case 'started':
        return _buildRideStartedSection(ride);
      case 'pending':
      case 'pending_reschedule':
        return _buildUpcomingRideSection(ride);
      default:
        return Card(
          child: ListTile(
            title: Text('Ride for ${ride.serviceType}'),
            subtitle: Text('Status: ${ride.status}'),
          ),
        );
    }
  }

  Widget _buildHeader(AsyncValue<user_model.User> userProfileAsyncValue) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Scaffold.of(context).openDrawer(),
          child: Row(
            children: [
              userProfileAsyncValue.when(
                data:
                    (user) => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 2.0),
                  ),
                  child: CircleAvatar(
                    radius: screenWidth * 0.08,
                    backgroundImage:
                    user.profilePictureUrl != null &&
                        user.profilePictureUrl!.isNotEmpty
                        ? NetworkImage(user.profilePictureUrl!)
                        : const AssetImage(
                      'assets/images/png/profile_pic.png',
                    )
                    as ImageProvider,
                  ),
                ),
                loading:
                    () => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 2.0),
                  ),
                  child: CircleAvatar(
                    radius: screenWidth * 0.08,
                    child: const CircularProgressIndicator(),
                  ),
                ),
                error:
                    (err, stack) => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 2.0),
                  ),
                  child: CircleAvatar(
                    radius: screenWidth * 0.08,
                    backgroundImage: const AssetImage(
                      'assets/images/png/profile_pic.png',
                    ),
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello'.tr(),
                    style: TextStyle(
                      fontSize: screenWidth * 0.06,
                      color: Colors.black,
                    ),
                  ),
                  userProfileAsyncValue.when(
                    data:
                        (user) => Text(
                      user.name ?? 'User',
                      style: TextStyle(
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    loading:
                        () => Text(
                      'Loading...',
                      style: TextStyle(
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    error:
                        (err, stack) => Text(
                      'User Name',
                      style: TextStyle(
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    'online'.tr(),
                    style: const TextStyle(fontSize: 14, color: Colors.blue),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRideStartedSection(Ride ride) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isPrivRideStartedExpanded = !_isPrivRideStartedExpanded;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your_Ride_has_started'.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Estimated_distance_till_drop_off'.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorManager.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  '25_KM'.tr(), // This might need a value from the API if available
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                ),
                Icon(
                  _isPrivRideStartedExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.black,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.check, color: ColorManager.blue, size: 20),
                    Expanded(
                      child: DottedLine(
                        dashColor: ColorManager.blue,
                        lineThickness: 2.0,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ColorManager.blue, width: 2),
                      ),
                      child: Image.asset(
                        ride.serviceType == 'car'
                            ? 'assets/images/png/car.png'
                            : 'assets/images/png/smallBus.png',
                        width: 30,
                        height: 30,
                      ),
                    ),
                    Expanded(
                      child: DottedLine(
                        dashColor: Colors.grey.shade400,
                        lineThickness: 2.0,
                      ),
                    ),
                    Icon(Icons.circle, color: ColorManager.blue, size: 12),
                  ],
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Started'.tr(),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Drop_Off'.tr(),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ride.driver?.name ?? 'Driver Name'.tr(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ride.car?.fullName ?? 'Car Details'.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        color: ColorManager.darkGray,
                      ),
                    ),
                  ],
                ),
                Text(
                  ride.car?.plate ?? '',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    debugPrint('Track Vehicle tapped');
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: ColorManager.blue,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Track_Vehicle'.tr(),
                        style: TextStyle(
                          color: ColorManager.blue,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: ColorManager.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Image.asset(
                        'assets/images/png/chat.png',
                        width: 42,
                        height: 42,
                        color: ColorManager.blue,
                      ),
                      onPressed: () {
                        debugPrint('Chat tapped');
                      },
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: Image.asset(
                        'assets/images/png/dial.png',
                        width: 42,
                        height: 42,
                      ),
                      onPressed: () async {
                        final Uri launchUri = Uri(
                          scheme: 'tel',
                          path: _driverPhoneNumber, // This should come from API if available
                        );
                        if (await canLaunchUrl(launchUri)) {
                          await launchUrl(launchUri);
                        } else {
                          debugPrint('Could not launch phone dialer.');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            if (_isPrivRideStartedExpanded)
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Column(
                  children: [
                    const Divider(
                      height: 20,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    Text(
                      'Wish_to_reschedule_or_Cancel_this_upcoming_ride'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                          child: Text(
                            'Reschedule'.tr(),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            _showCancelRideBottomSheet(context);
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
                          child: Text(
                            'Cancel'.tr(),
                            style: const TextStyle(fontSize: 16),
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
    );
  }


  ////////////////////////////////////////////////////////




  // Widget _buildPrivRideStartedSection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isPrivRideStartedExpanded = !_isPrivRideStartedExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     'Your_Ride_has_started'.tr(),
  //                     style: const TextStyle(
  //                       fontSize: 18,
  //                       fontWeight: FontWeight.w300,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     'Estimated_distance_till_drop_off'.tr(),
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       color: ColorManager.blue,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               Text(
  //                 '25_KM'.tr(),
  //                 style: TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                   color: ColorManager.blue,
  //                 ),
  //               ),
  //
  //               Icon(
  //                 _isPrivRideStartedExpanded
  //                     ? Icons.keyboard_arrow_up
  //                     : Icons.keyboard_arrow_down,
  //                 color: Colors.black,
  //                 size: 20,
  //               ),
  //
  //
  //
  //             ],
  //           ),
  //           const SizedBox(height: 20),
  //           Column(
  //             children: [
  //               Row(
  //                 children: [
  //                   Icon(Icons.check, color: ColorManager.blue, size: 20),
  //                   Expanded(
  //                     child: DottedLine(
  //                       dashColor: ColorManager.blue,
  //                       lineThickness: 2.0,
  //                     ),
  //                   ),
  //                   Container(
  //                     padding: const EdgeInsets.all(4),
  //                     decoration: BoxDecoration(
  //                       shape: BoxShape.circle,
  //                       border: Border.all(color: ColorManager.blue, width: 2),
  //                     ),
  //                     child: Image.asset(
  //                       'assets/images/png/car.png',
  //                       width: 30,
  //                       height: 30,
  //                     ),
  //                   ),
  //                   Expanded(
  //                     child: DottedLine(
  //                       dashColor: Colors.grey.shade400,
  //                       lineThickness: 2.0,
  //                     ),
  //                   ),
  //                   Icon(Icons.circle, color: ColorManager.blue, size: 12),
  //                 ],
  //               ),
  //               const SizedBox(height: 4),
  //               Padding(
  //                 padding: const EdgeInsets.only(right: 8.0),
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Text(
  //                       'Started'.tr(),
  //                       style: TextStyle(
  //                         color: Colors.grey.shade600,
  //                         fontSize: 12,
  //                       ),
  //                     ),
  //                     Text(
  //                       'Drop_Off'.tr(),
  //                       style: TextStyle(
  //                         color: Colors.grey.shade600,
  //                         fontSize: 12,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //           const SizedBox(height: 20),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     'Mohamed Rezk'.tr(),
  //                     style: const TextStyle(
  //                       fontSize: 16,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     'Silver BYD SUV'.tr(),
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.w300,
  //                       color: ColorManager.darkGray,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               const Text(
  //                 'ق ب ع 2847',
  //                 style: TextStyle(
  //                   fontSize: 18,
  //                   fontWeight: FontWeight.bold,
  //                   color: Colors.black,
  //                   fontFamily: 'ArabicFont',
  //                 ),
  //               ),
  //             ],
  //           ),
  //           const Divider(height: 30),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               GestureDetector(
  //                 onTap: () {
  //                   debugPrint('Track Vehicle tapped');
  //                 },
  //                 child: Row(
  //                   children: [
  //                     Icon(
  //                       Icons.location_on_outlined,
  //                       color: ColorManager.blue,
  //                       size: 24,
  //                     ),
  //                     const SizedBox(width: 8),
  //                     Text(
  //                       'Track_Vehicle'.tr(),
  //                       style: TextStyle(
  //                         color: ColorManager.blue,
  //                         fontSize: 14,
  //                         fontWeight: FontWeight.w600,
  //                         decoration: TextDecoration.underline,
  //                         decorationColor: ColorManager.blue,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               Row(
  //                 children: [
  //                   IconButton(
  //                     icon: Image.asset(
  //                       'assets/images/png/chat.png',
  //                       width: 42,
  //                       height: 42,
  //                       color: ColorManager.blue,
  //                     ),
  //                     onPressed: () {
  //                       debugPrint('Chat tapped');
  //                     },
  //                   ),
  //                   const SizedBox(width: 10),
  //                   IconButton(
  //                     icon: Image.asset(
  //                       'assets/images/png/dial.png',
  //                       width: 42,
  //                       height: 42,
  //                     ),
  //                     onPressed: () async {
  //                       final Uri launchUri = Uri(
  //                         scheme: 'tel',
  //                         path: _driverPhoneNumber,
  //                       );
  //                       if (await canLaunchUrl(launchUri)) {
  //                         await launchUrl(launchUri);
  //                       } else {
  //                         debugPrint('Could not launch phone dialer.');
  //                       }
  //                     },
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //           if (_isPrivRideStartedExpanded)
  //             Padding(
  //               padding: const EdgeInsets.only(top: 10.0),
  //               child: Column(
  //                 children: [
  //                   const Divider(
  //                     height: 20,
  //                     thickness: 1,
  //                     indent: 20,
  //                     endIndent: 20,
  //                     color: ColorManager.divider,
  //                   ),
  //                   Text(
  //                     'Wish_to_reschedule_or_Cancel_this_upcoming_ride'.tr(),
  //                     style: TextStyle(
  //                       fontWeight: FontWeight.w600,
  //                       fontSize: 14,
  //                     ),
  //                     textAlign: TextAlign.center,
  //                   ),
  //                   const SizedBox(height: 10),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       ElevatedButton(
  //                         onPressed: () {
  //                           _showRescheduleBottomSheet(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           backgroundColor: ColorManager.darkGray,
  //                           foregroundColor: ColorManager.white,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Reschedule'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                       OutlinedButton(
  //                         onPressed: () {
  //                           _showCancelRideBottomSheet(context);
  //                         },
  //                         style: OutlinedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           side: const BorderSide(
  //                             color: Color(0xFF9E9E9E),
  //                           ),
  //                           foregroundColor: const Color(0xFF2C3E50),
  //                           backgroundColor: ColorManager.transparent,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Cancel'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }




  Widget _buildDriverOnWaySection(Ride ride) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isPrivDriverOnWayExpanded = !_isPrivDriverOnWayExpanded;
        });
      },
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
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: ride.serviceType == 'car'
                                ? 'Your_Driver'.tr()
                                : 'Your_Bus'.tr(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              color: ColorManager.blue,
                            ),
                          ),
                          TextSpan(
                            text: 'on_way'.tr(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: ColorManager.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '4_mins'.tr(), // This should come from WebSocket/API if available
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue,
                        ),
                      ),
                      Icon(
                        _isPrivDriverOnWayExpanded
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
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 10.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ... Progress bar UI ...
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.driver?.name ?? 'Driver Name'.tr(),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ColorManager.darkGray,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ride.car?.fullName ?? 'Car Details'.tr(),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w300,
                              color: ColorManager.darkGray,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        ride.car?.plate ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, Routes.TrackRoute);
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
                      Row(
                        children: [
                          IconButton(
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
                                      (context) => const ChatDriverScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          IconButton(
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
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Could not launch phone dialer.',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_isPrivDriverOnWayExpanded)
                  // ... Reschedule/Cancel expanded view
                    Container(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildUpcomingRideSection(Ride ride) {
    final bool isCar = ride.serviceType == 'car';
    final String imagePath = isCar
        ? 'assets/images/png/car1.png'
        : 'assets/images/png/smallBus.png';
    final String titlePrefix = 'Your_Upcoming'.tr();
    final String titleSuffix = isCar ? 'Ride'.tr() : 'Bus'.tr();
    final bool isSchoolBus = ride.serviceType == 'school_bus';


    return GestureDetector(
      onTap: () {
        setState(() {
          _isRidePrivSectionExpanded = !_isRidePrivSectionExpanded;
        });
      },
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
                  Flexible(
                    child: Row(
                      children: [
                        Image.asset(imagePath, color: ColorManager.blue),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: titlePrefix,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: ColorManager.blue,
                                  ),
                                ),
                                TextSpan(
                                  text: ' $titleSuffix',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.normal,
                                    color: ColorManager.blue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        _formatTime(ride.pickUpTime),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue,
                        ),
                      ),
                      Icon(
                        _isRidePrivSectionExpanded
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
            if (_isRidePrivSectionExpanded)
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Column(
                  children: [
                    const Divider(
                      height: 20,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!isSchoolBus)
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
                            child: Text(
                              'Reschedule'.tr(),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        OutlinedButton(
                          onPressed: () {
                            _showCancelRideBottomSheet(context, isSchoolBus: isSchoolBus);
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
                          child: Text(
                            'Cancel'.tr(),
                            style: const TextStyle(fontSize: 16),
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
    );
  }

  //
  // Widget _buildServicesSection(
  //     AsyncValue<user_model.User> userProfileAsyncValue,
  //     ) {
  //   final screenHeight = MediaQuery.of(context).size.height;
  //
  //   return SingleChildScrollView(
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Padding(
  //           padding: const EdgeInsets.all(10.0),
  //           child: Text(
  //             'Services'.tr(),
  //             style: TextStyle(
  //               fontSize: 20,
  //               fontWeight: FontWeight.bold,
  //               color: ColorManager.darkGray,
  //             ),
  //           ),
  //         ),
  //         SizedBox(height: screenHeight * 0.015),
  //         userProfileAsyncValue.when(
  //           data: (user) {
  //             final subscriptions = user.subscriptions;
  //             return Column(
  //               children: [
  //                 _buildServiceCard(
  //                   context,
  //                   title: 'Private_Car'.tr(),
  //                   imagePath: 'assets/images/png/privateCar.png',
  //                   count: subscriptions.privateCar,
  //                   onTap: () {
  //                     if (subscriptions.privateCar > 0) {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder:
  //                               (context) => const PrivateSubscriptionScreen(),
  //                         ),
  //                       );
  //                     } else {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => const PrivateCarServiceScreen(),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                 ),
  //                 SizedBox(height: screenHeight * 0.015),
  //                 _buildServiceCard(
  //                   context,
  //                   title: 'University_Bus'.tr(),
  //                   imagePath: 'assets/images/png/universityBus.png',
  //                   count: subscriptions.universityBus,
  //                   onTap: () {
  //                     if (subscriptions.universityBus > 0) {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder:
  //                               (context) => const UniversitySubscriptionScreen(),
  //                         ),
  //                       );
  //                     } else {
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder:
  //                               (context) => const UniversityBusServiceScreen(),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                 ),
  //                 SizedBox(height: screenHeight * 0.015),
  //                 // if (subscriptions.schoolBus >= 1)
  //                 _buildServiceCard(
  //                     context,
  //                     title: 'School_Bus'.tr(),
  //                     imagePath: 'assets/images/png/schoolBus.png',
  //                     count: subscriptions.schoolBus,
  //                     onTap: () {
  //
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) =>SchoolBusTrackingScreen(),
  //                         ),
  //                       );
  //                     }
  //
  //                 ),
  //               ],
  //             );
  //           },
  //           loading: () => const Center(child: CircularProgressIndicator()),
  //           error: (error, stack) => Center(child: Text('Error: $error')),
  //         ),
  //       ],
  //     ),
  //   );
  // }
// Inside the _buildServiceCard method
//   Widget _buildServiceCard(
//       BuildContext context, {
//         required String title,
//         required String imagePath,
//         required int count,
//         required VoidCallback onTap,
//       }) {
//     final screenWidth = MediaQuery.of(context).size.width;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         height: 70,
//         decoration: BoxDecoration(
//           color: ColorManager.lightBlue1,
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//
//               Expanded(
//                 flex: 7,
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                     color: ColorManager.darkGray,
//                     overflow: TextOverflow.ellipsis, // Add this to handle long titles
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//
//               Expanded(
//                 flex: 7,
//                 child: Text(
//                   '$count  ${'Active_Subscriptions'.tr()}',
//                   textAlign: TextAlign.right, // Align text to the right
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: ColorManager.blue,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8), // Add space before the icon
//               Icon(
//                 Icons.arrow_forward_ios,
//                 color: ColorManager.darkGray,
//                 size: 20,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }




  ///////////////////////////////////////////////////////////////





  // Widget _buildUniRideStartedSection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isUniBusStarted = !_isUniBusStarted;
  //       });
  //     },
  //
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     'Your_Ride_has_started'.tr(),
  //                     style: const TextStyle(
  //                       fontSize: 18,
  //                       fontWeight: FontWeight.w300,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     'Estimated_distance_till_drop_off'.tr(),
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       color: ColorManager.blue,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               Text(
  //                 '25_KM'.tr(),
  //                 style: TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                   color: ColorManager.blue,
  //                 ),
  //               ),
  //               Icon(
  //                 _isSchoolBusStartedExpanded
  //                     ? Icons.keyboard_arrow_up
  //                     : Icons.keyboard_arrow_down,
  //                 color: Colors.black,
  //                 size: 20,
  //               ),
  //             ],
  //           ),
  //           const SizedBox(height: 20),
  //           Column(
  //             children: [
  //               Row(
  //                 children: [
  //                   Icon(Icons.check, color: ColorManager.blue, size: 20),
  //                   Expanded(
  //                     child: DottedLine(
  //                       dashColor: ColorManager.blue,
  //                       lineThickness: 2.0,
  //                     ),
  //                   ),
  //                   Container(
  //                     padding: const EdgeInsets.all(4),
  //                     decoration: BoxDecoration(
  //                       shape: BoxShape.circle,
  //                       border: Border.all(color: ColorManager.blue, width: 2),
  //                     ),
  //                     child: Image.asset(
  //                       'assets/images/png/smallBus.png',
  //                       width: 30,
  //                       height: 30,
  //                     ),
  //                   ),
  //                   Expanded(
  //                     child: DottedLine(
  //                       dashColor: Colors.grey.shade400,
  //                       lineThickness: 2.0,
  //                     ),
  //                   ),
  //                   Icon(Icons.circle, color: ColorManager.blue, size: 12),
  //                 ],
  //               ),
  //               const SizedBox(height: 4),
  //               Padding(
  //                 padding: const EdgeInsets.only(right: 8.0),
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Text(
  //                       'Started'.tr(),
  //                       style: TextStyle(
  //                         color: Colors.grey.shade600,
  //                         fontSize: 12,
  //                       ),
  //                     ),
  //                     Text(
  //                       'Drop_Off'.tr(),
  //                       style: TextStyle(
  //                         color: Colors.grey.shade600,
  //                         fontSize: 12,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //           const SizedBox(height: 20),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   GestureDetector(
  //                     onTap: () {
  //                       Navigator.pushNamed(context, Routes.TrackRoute);
  //                       debugPrint('Track Vehicle tapped');
  //                     },
  //                     child: Row(
  //                       children: [
  //                         Icon(
  //                           Icons.location_on_outlined,
  //                           color: ColorManager.blue,
  //                           size: 24,
  //                         ),
  //                         const SizedBox(width: 8),
  //                         Text(
  //                           'Track_Vehicle'.tr(),
  //                           style: TextStyle(
  //                             color: ColorManager.blue,
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w600,
  //                             decoration: TextDecoration.underline,
  //                             decorationColor: ColorManager.blue,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               const SizedBox(height: 4),
  //               Column(
  //                 children: [
  //                   const Text(
  //                     'ق ب ع 2847',
  //                     style: TextStyle(
  //                       fontSize: 18,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.black,
  //                       fontFamily: 'ArabicFont',
  //                     ),
  //                   ),
  //                   Text(
  //                     'Silver BYD SUV'.tr(),
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.w300,
  //                       color: ColorManager.darkGray,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //           if(_isUniBusStarted)
  //
  //             Padding(
  //               padding: const EdgeInsets.only(top: 10.0),
  //               child: Column(
  //                 children: [
  //                   const Divider(
  //                     height: 20,
  //                     thickness: 1,
  //                     indent: 20,
  //                     endIndent: 20,
  //                     color: ColorManager.divider,
  //                   ),
  //                   Text(
  //                     'Wish_to_reschedule_or_Cancel_this_upcoming_ride'.tr(),
  //                     style: TextStyle(
  //                       fontWeight: FontWeight.w600,
  //                       fontSize: 14,
  //                     ),
  //                     textAlign: TextAlign.center,
  //                   ),
  //                   const SizedBox(height: 10),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       ElevatedButton(
  //                         onPressed: () {
  //                           _showRescheduleBottomSheet(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           backgroundColor: ColorManager.darkGray,
  //                           foregroundColor: ColorManager.white,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Reschedule'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                       OutlinedButton(
  //                         onPressed: () {
  //                           _showCancelRideBottomSheet(context);
  //                         },
  //                         style: OutlinedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           side: const BorderSide(
  //                             color: Color(0xFF9E9E9E),
  //                           ),
  //                           foregroundColor: const Color(0xFF2C3E50),
  //                           backgroundColor: ColorManager.transparent,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Cancel'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }




  /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////





  // Widget _buildSchoolRideStartedSection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isSchoolBusStartedExpanded = !_isSchoolBusStartedExpanded;
  //       });
  //     },
  //
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     'Your_Ride_has_started'.tr(),
  //                     style: const TextStyle(
  //                       fontSize: 18,
  //                       fontWeight: FontWeight.w300,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     'Estimated_distance_till_drop_off'.tr(),
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       color: ColorManager.blue,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               Text(
  //                 '25_KM'.tr(),
  //                 style: TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                   color: ColorManager.blue,
  //                 ),
  //               ),
  //               Icon(
  //                 _isSchoolBusStartedExpanded
  //                     ? Icons.keyboard_arrow_up
  //                     : Icons.keyboard_arrow_down,
  //                 color: Colors.black,
  //                 size: 20,
  //               ),
  //             ],
  //           ),
  //           const SizedBox(height: 20),
  //           Column(
  //             children: [
  //               Row(
  //                 children: [
  //                   Icon(Icons.check, color: ColorManager.blue, size: 20),
  //                   Expanded(
  //                     child: DottedLine(
  //                       dashColor: ColorManager.blue,
  //                       lineThickness: 2.0,
  //                     ),
  //                   ),
  //                   Container(
  //                     padding: const EdgeInsets.all(4),
  //                     decoration: BoxDecoration(
  //                       shape: BoxShape.circle,
  //                       border: Border.all(color: ColorManager.blue, width: 2),
  //                     ),
  //                     child: Image.asset(
  //                       'assets/images/png/smallBus.png',
  //                       width: 30,
  //                       height: 30,
  //                     ),
  //                   ),
  //                   Expanded(
  //                     child: DottedLine(
  //                       dashColor: Colors.grey.shade400,
  //                       lineThickness: 2.0,
  //                     ),
  //                   ),
  //                   Icon(Icons.circle, color: ColorManager.blue, size: 12),
  //                 ],
  //               ),
  //               const SizedBox(height: 4),
  //               Padding(
  //                 padding: const EdgeInsets.only(right: 8.0),
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Text(
  //                       'Started'.tr(),
  //                       style: TextStyle(
  //                         color: Colors.grey.shade600,
  //                         fontSize: 12,
  //                       ),
  //                     ),
  //                     Text(
  //                       'Drop_Off'.tr(),
  //                       style: TextStyle(
  //                         color: Colors.grey.shade600,
  //                         fontSize: 12,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //           const SizedBox(height: 20),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   GestureDetector(
  //                     onTap: () {
  //                       Navigator.pushNamed(context, Routes.TrackRoute);
  //                       debugPrint('Track Vehicle tapped');
  //                     },
  //                     child: Row(
  //                       children: [
  //                         Icon(
  //                           Icons.location_on_outlined,
  //                           color: ColorManager.blue,
  //                           size: 24,
  //                         ),
  //                         const SizedBox(width: 8),
  //                         Text(
  //                           'Track_Vehicle'.tr(),
  //                           style: TextStyle(
  //                             color: ColorManager.blue,
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w600,
  //                             decoration: TextDecoration.underline,
  //                             decorationColor: ColorManager.blue,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               const SizedBox(height: 4),
  //               Column(
  //                 children: [
  //                   const Text(
  //                     'ق ب ع 2847',
  //                     style: TextStyle(
  //                       fontSize: 18,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.black,
  //                       fontFamily: 'ArabicFont',
  //                     ),
  //                   ),
  //                   Text(
  //                     'Silver BYD SUV'.tr(),
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.w300,
  //                       color: ColorManager.darkGray,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //           if(_isSchoolBusStartedExpanded)
  //
  //             Padding(
  //               padding: const EdgeInsets.only(top: 10.0),
  //               child: Column(
  //                 children: [
  //                   const Divider(
  //                     height: 20,
  //                     thickness: 1,
  //                     indent: 20,
  //                     endIndent: 20,
  //                     color: ColorManager.divider,
  //                   ),
  //                   Text(
  //                     'Wish_to_reschedule_or_Cancel_this_upcoming_ride'.tr(),
  //                     style: TextStyle(
  //                       fontWeight: FontWeight.w600,
  //                       fontSize: 14,
  //                     ),
  //                     textAlign: TextAlign.center,
  //                   ),
  //                   const SizedBox(height: 10),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       ElevatedButton(
  //                         onPressed: () {
  //                           _showRescheduleBottomSheet(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           backgroundColor: ColorManager.darkGray,
  //                           foregroundColor: ColorManager.white,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Reschedule'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                       OutlinedButton(
  //                         onPressed: () {
  //                           _showCancelRideBottomSheet(context);
  //                         },
  //                         style: OutlinedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           side: const BorderSide(
  //                             color: Color(0xFF9E9E9E),
  //                           ),
  //                           foregroundColor: const Color(0xFF2C3E50),
  //                           backgroundColor: ColorManager.transparent,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Cancel'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  ////////////////////////////////////////////////////////////////////////////////







  // Widget _buildSchoolBusRideSection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isUpcomingSchoolBusExpanded = !_isUpcomingSchoolBusExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 10.0),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Flexible(
  //                   child: Row(
  //                     children: [
  //                       Image.asset(
  //                         'assets/images/png/smallBus.png',
  //                         color: ColorManager.blue,
  //                       ),
  //                       const SizedBox(width: 10),
  //                       Flexible(
  //                         child: Text.rich(
  //                           TextSpan(
  //                             children: [
  //                               TextSpan(
  //                                 text: 'Upcoming_Bus'.tr(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: ColorManager.blue,
  //                                 ),
  //                               ),
  //                               TextSpan(
  //                                 text: 'Pick_Up'.tr(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   fontWeight: FontWeight.normal,
  //                                   color: ColorManager.blue,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           overflow: TextOverflow.ellipsis,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '6:45_AM'.tr(),
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: ColorManager.blue,
  //                       ),
  //                     ),
  //                     Icon(
  //                       _isUpcomingSchoolBusExpanded
  //                           ? Icons.keyboard_arrow_up
  //                           : Icons.keyboard_arrow_down,
  //                       color: Colors.black,
  //                       size: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //           if (_isUpcomingSchoolBusExpanded)
  //             Padding(
  //               padding: const EdgeInsets.only(top: 10.0),
  //               child: Column(
  //                 children: [
  //                   const Divider(
  //                     height: 20,
  //                     thickness: 1,
  //                     indent: 20,
  //                     endIndent: 20,
  //                     color: ColorManager.divider,
  //                   ),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       Center(
  //                         child: OutlinedButton(
  //                           onPressed: () {
  //                             _showCancelRideBottomSheet(
  //                               context,
  //                               isSchoolBus: true,
  //                             );
  //                           },
  //                           style: OutlinedButton.styleFrom(
  //                             minimumSize: const Size(126, 45),
  //                             side: const BorderSide(color: Color(0xFF9E9E9E)),
  //                             foregroundColor: const Color(0xFF2C3E50),
  //                             backgroundColor: ColorManager.transparent,
  //                             shape: RoundedRectangleBorder(
  //                               borderRadius: BorderRadius.circular(15),
  //                             ),
  //                           ),
  //                           child: Text(
  //                             'Cancel'.tr(),
  //                             style: const TextStyle(fontSize: 16),
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }



  ////////////////////////////////////////////////////////////////////////////////


  // Widget _buildRidePrivSection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isRidePrivSectionExpanded = !_isRidePrivSectionExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 10.0),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Flexible(
  //                   child: Row(
  //                     children: [
  //                       Image.asset(
  //                         'assets/images/png/car1.png',
  //                         color: ColorManager.blue,
  //                       ),
  //                       const SizedBox(width: 10),
  //                       Flexible(
  //                         child: Text.rich(
  //                           TextSpan(
  //                             children: [
  //                               TextSpan(
  //                                 text: 'Your_Upcoming'.tr(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: ColorManager.blue,
  //                                 ),
  //                               ),
  //                               TextSpan(
  //                                 text: 'Ride'.tr(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   fontWeight: FontWeight.normal,
  //                                   color: ColorManager.blue,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '8:00_AM'.tr(),
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: ColorManager.blue,
  //                       ),
  //                     ),
  //                     Icon(
  //                       _isRidePrivSectionExpanded
  //                           ? Icons.keyboard_arrow_up
  //                           : Icons.keyboard_arrow_down,
  //                       color: Colors.black,
  //                       size: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //           if (_isRidePrivSectionExpanded)
  //             Padding(
  //               padding: const EdgeInsets.only(top: 10.0),
  //               child: Column(
  //                 children: [
  //                   const Divider(
  //                     height: 20,
  //                     thickness: 1,
  //                     indent: 20,
  //                     endIndent: 20,
  //                     color: ColorManager.divider,
  //                   ),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       ElevatedButton(
  //                         onPressed: () {
  //                           _showRescheduleBottomSheet(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           backgroundColor: ColorManager.darkGray,
  //                           foregroundColor: ColorManager.white,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Reschedule'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                       OutlinedButton(
  //                         onPressed: () {
  //                           _showCancelRideBottomSheet(context);
  //                         },
  //                         style: OutlinedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           side: const BorderSide(color: Color(0xFF9E9E9E)),
  //                           foregroundColor: const Color(0xFF2C3E50),
  //                           backgroundColor: ColorManager.transparent,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Cancel'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  ////////////////////////////////////////////////////////////////////////////////////////




  // Widget _buildRideUniSection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isRideUniSectionExpanded = !_isRideUniSectionExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 10.0),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Flexible(
  //                   child: Row(
  //                     children: [
  //                       Image.asset(
  //                         'assets/images/png/smallBus.png',
  //                         color: ColorManager.blue,
  //                       ),
  //                       const SizedBox(width: 10),
  //                       Flexible(
  //                         child: Text.rich(
  //                           TextSpan(
  //                             children: [
  //                               TextSpan(
  //                                 text: 'Your_Upcoming'.tr(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: ColorManager.blue,
  //                                 ),
  //                               ),
  //                               TextSpan(
  //                                 text: 'Ride'.tr(),
  //                                 style: TextStyle(
  //                                   fontSize: 18,
  //                                   fontWeight: FontWeight.normal,
  //                                   color: ColorManager.blue,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '8:00_AM'.tr(),
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: ColorManager.blue,
  //                       ),
  //                     ),
  //                     Icon(
  //                       _isRideUniSectionExpanded
  //                           ? Icons.keyboard_arrow_up
  //                           : Icons.keyboard_arrow_down,
  //                       color: Colors.black,
  //                       size: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //           if (_isRideUniSectionExpanded)
  //             Padding(
  //               padding: const EdgeInsets.only(top: 10.0),
  //               child: Column(
  //                 children: [
  //                   const Divider(
  //                     height: 20,
  //                     thickness: 1,
  //                     indent: 20,
  //                     endIndent: 20,
  //                     color: ColorManager.divider,
  //                   ),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       ElevatedButton(
  //                         onPressed: () {
  //                           _showRescheduleBottomSheet(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           backgroundColor: ColorManager.darkGray,
  //                           foregroundColor: ColorManager.white,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Reschedule'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                       OutlinedButton(
  //                         onPressed: () {
  //                           _showCancelRideBottomSheet(context);
  //                         },
  //                         style: OutlinedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           side: const BorderSide(color: Color(0xFF9E9E9E)),
  //                           foregroundColor: const Color(0xFF2C3E50),
  //                           backgroundColor: ColorManager.transparent,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Cancel'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  //////////////////////////////////////////////////////////////////////////////////////////


  // Widget _buildPrivDriverOnWaySection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isPrivDriverOnWayExpanded = !_isPrivDriverOnWayExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 10.0),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Flexible(
  //                   child: Text.rich(
  //                     TextSpan(
  //                       children: [
  //                         TextSpan(
  //                           text: 'Your_Driver'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w400,
  //                             color: ColorManager.blue,
  //                           ),
  //                         ),
  //                         TextSpan(
  //                           text: 'on_way'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w700,
  //                             color: ColorManager.blue,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '4_mins'.tr(),
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: ColorManager.blue,
  //                       ),
  //                     ),
  //                     Icon(
  //                       _isPrivDriverOnWayExpanded
  //                           ? Icons.keyboard_arrow_up
  //                           : Icons.keyboard_arrow_down,
  //                       color: Colors.black,
  //                       size: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.symmetric(
  //               horizontal: 10.0,
  //               vertical: 10.0,
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const SizedBox(height: 10),
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             children: [
  //                               Image.asset('assets/images/png/car.png'),
  //                               const SizedBox(width: 8),
  //                               Expanded(
  //                                 child: DottedLine(
  //                                   dashLength: 4.0,
  //                                   dashGapLength: 2.0,
  //                                   lineThickness: 2.0,
  //                                   dashColor: ColorManager.black,
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.only(left: 1.0),
  //                                 child: Icon(
  //                                   Icons.circle_outlined,
  //                                   color: ColorManager.blue,
  //                                   size: 10,
  //                                 ),
  //                               ),
  //                               Expanded(
  //                                 child: DottedLine(
  //                                   dashLength: 4.0,
  //                                   dashGapLength: 2.0,
  //                                   lineThickness: 2.0,
  //                                   dashColor: ColorManager.black,
  //                                 ),
  //                               ),
  //                               Icon(
  //                                 Icons.circle,
  //                                 color: ColorManager.blue,
  //                                 size: 8,
  //                               ),
  //                             ],
  //                           ),
  //                           Padding(
  //                             padding: const EdgeInsets.symmetric(
  //                               horizontal: 20,
  //                             ),
  //                             child: Row(
  //                               mainAxisAlignment:
  //                               MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text(
  //                                   'Pick_Up'.tr(),
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: ColorManager.darkGray,
  //                                   ),
  //                                 ),
  //                                 Text(
  //                                   'Drop_off'.tr(),
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: ColorManager.darkGray,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 25),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           'Mohamed_Rezk'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w600,
  //                             color: ColorManager.darkGray,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 4),
  //                         Text(
  //                           'Silver BYD SUV',
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w300,
  //                             color: ColorManager.darkGray,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                     const Text(
  //                       'ق ب ع 2847',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: Colors.black,
  //                         fontFamily: 'ArabicFont',
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 20),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     GestureDetector(
  //                       onTap: () {
  //                         Navigator.pushNamed(context, Routes.TrackRoute);
  //                         debugPrint('Track Vehicle tapped');
  //                       },
  //                       child: Row(
  //                         mainAxisAlignment: MainAxisAlignment.start,
  //                         children: [
  //                           Image.asset(
  //                             'assets/images/png/map-pin.png',
  //                             color: ColorManager.blue,
  //                             width: 18,
  //                             height: 20,
  //                           ),
  //                           const SizedBox(width: 5),
  //                           Container(
  //                             padding: const EdgeInsets.symmetric(
  //                               vertical: 8,
  //                             ),
  //                             decoration: BoxDecoration(
  //                               border: Border(
  //                                 bottom: BorderSide(
  //                                   color: ColorManager.blue,
  //                                   width: 2,
  //                                 ),
  //                               ),
  //                             ),
  //                             child: Text(
  //                               'Track_Vehicle'.tr(),
  //                               style: TextStyle(
  //                                 color: ColorManager.blue,
  //                                 fontSize: 14,
  //                                 fontWeight: FontWeight.w600,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     Row(
  //                       children: [
  //                         IconButton(
  //                           icon: Image.asset(
  //                             'assets/images/png/chat.png',
  //                             width: 42,
  //                             height: 42,
  //                             color: ColorManager.blue,
  //                           ),
  //                           onPressed: () {
  //                             Navigator.push(
  //                               context,
  //                               MaterialPageRoute(
  //                                 builder:
  //                                     (context) => const ChatDriverScreen(),
  //                               ),
  //                             );
  //                           },
  //                         ),
  //                         const SizedBox(width: 10),
  //                         IconButton(
  //                           icon: Image.asset(
  //                             'assets/images/png/dial.png',
  //                             width: 42,
  //                             height: 42,
  //                           ),
  //                           onPressed: () async {
  //                             final Uri launchUri = Uri(
  //                               scheme: 'tel',
  //                               path: _driverPhoneNumber,
  //                             );
  //                             if (await canLaunchUrl(launchUri)) {
  //                               await launchUrl(launchUri);
  //                             } else {
  //                               ScaffoldMessenger.of(context).showSnackBar(
  //                                 const SnackBar(
  //                                   content: Text(
  //                                     'Could not launch phone dialer.',
  //                                   ),
  //                                 ),
  //                               );
  //                             }
  //                           },
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 20),
  //
  //                 if (_isPrivDriverOnWayExpanded)
  //                   Padding(
  //                     padding: const EdgeInsets.only(top: 10.0),
  //                     child: Column(
  //                       children: [
  //                         const Divider(
  //                           height: 20,
  //                           thickness: 1,
  //                           indent: 20,
  //                           endIndent: 20,
  //                           color: ColorManager.divider,
  //                         ),
  //                         Text(
  //                           'Wish_to_reschedule_or_Cancel_this_upcoming_ride'.tr(),
  //                           style: TextStyle(
  //                             fontWeight: FontWeight.w600,
  //                             fontSize: 14,
  //                           ),
  //                           textAlign: TextAlign.center,
  //                         ),
  //                         const SizedBox(height: 10),
  //                         Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                           children: [
  //                             ElevatedButton(
  //                               onPressed: () {
  //                                 _showRescheduleBottomSheet(context);
  //                               },
  //                               style: ElevatedButton.styleFrom(
  //                                 minimumSize: const Size(126, 45),
  //                                 backgroundColor: ColorManager.darkGray,
  //                                 foregroundColor: ColorManager.white,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(15),
  //                                 ),
  //                               ),
  //                               child: Text(
  //                                 'Reschedule'.tr(),
  //                                 style: const TextStyle(fontSize: 16),
  //                               ),
  //                             ),
  //                             OutlinedButton(
  //                               onPressed: () {
  //                                 _showCancelRideBottomSheet(context);
  //                               },
  //                               style: OutlinedButton.styleFrom(
  //                                 minimumSize: const Size(126, 45),
  //                                 side: const BorderSide(
  //                                   color: Color(0xFF9E9E9E),
  //                                 ),
  //                                 foregroundColor: const Color(0xFF2C3E50),
  //                                 backgroundColor: ColorManager.transparent,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(15),
  //                                 ),
  //                               ),
  //                               child: Text(
  //                                 'Cancel'.tr(),
  //                                 style: const TextStyle(fontSize: 16),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  //////////////////////////////////////////////////////////////////////////////////////////


  // Widget _buildUniDriverOnWaySection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isUniDriverOnWayExpanded = !_isUniDriverOnWayExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 10.0),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Flexible(
  //                   child: Text.rich(
  //                     TextSpan(
  //                       children: [
  //                         TextSpan(
  //                           text: 'Your_Bus'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w400,
  //                             color: ColorManager.blue,
  //                           ),
  //                         ),
  //                         TextSpan(
  //                           text: 'is_on_his_way'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w700,
  //                             color: ColorManager.blue,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '4_mins'.tr(),
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: ColorManager.blue,
  //                       ),
  //                     ),
  //                     Icon(
  //                       _isUniDriverOnWayExpanded
  //                           ? Icons.keyboard_arrow_up
  //                           : Icons.keyboard_arrow_down,
  //                       color: Colors.black,
  //                       size: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.symmetric(
  //               horizontal: 10.0,
  //               vertical: 10.0,
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const SizedBox(height: 10),
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             children: [
  //                               Image.asset('assets/images/png/smallBus.png'),
  //                               const SizedBox(width: 8),
  //                               Expanded(
  //                                 child: DottedLine(
  //                                   dashLength: 4.0,
  //                                   dashGapLength: 2.0,
  //                                   lineThickness: 2.0,
  //                                   dashColor: ColorManager.black,
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.only(left: 1.0),
  //                                 child: Icon(
  //                                   Icons.circle_outlined,
  //                                   color: ColorManager.blue,
  //                                   size: 10,
  //                                 ),
  //                               ),
  //                               Expanded(
  //                                 child: DottedLine(
  //                                   dashLength: 4.0,
  //                                   dashGapLength: 2.0,
  //                                   lineThickness: 2.0,
  //                                   dashColor: ColorManager.black,
  //                                 ),
  //                               ),
  //                               Icon(
  //                                 Icons.circle,
  //                                 color: ColorManager.blue,
  //                                 size: 8,
  //                               ),
  //                             ],
  //                           ),
  //                           Padding(
  //                             padding: const EdgeInsets.symmetric(
  //                               horizontal: 20,
  //                             ),
  //                             child: Row(
  //                               mainAxisAlignment:
  //                               MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text(
  //                                   'Pick_Up'.tr(),
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: ColorManager.darkGray,
  //                                   ),
  //                                 ),
  //                                 Text(
  //                                   'Drop_off'.tr(),
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: ColorManager.darkGray,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 25),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           'Mohamed_Rezk'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w600,
  //                             color: ColorManager.darkGray,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 4),
  //                         Text(
  //                           'Silver BYD SUV',
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w300,
  //                             color: ColorManager.darkGray,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                     const Text(
  //                       'ق ب ع 2847',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: Colors.black,
  //                         fontFamily: 'ArabicFont',
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 20),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     GestureDetector(
  //                       onTap: () {
  //                         Navigator.pushNamed(context, Routes.TrackRoute);
  //                         debugPrint('Track Vehicle tapped');
  //                       },
  //                       child: Row(
  //                         mainAxisAlignment: MainAxisAlignment.start,
  //                         children: [
  //                           Image.asset(
  //                             'assets/images/png/map-pin.png',
  //                             color: ColorManager.blue,
  //                             width: 18,
  //                             height: 20,
  //                           ),
  //                           const SizedBox(width: 5),
  //                           Container(
  //                             padding: const EdgeInsets.symmetric(
  //                               vertical: 8,
  //                             ),
  //                             decoration: BoxDecoration(
  //                               border: Border(
  //                                 bottom: BorderSide(
  //                                   color: ColorManager.blue,
  //                                   width: 2,
  //                                 ),
  //                               ),
  //                             ),
  //                             child: Text(
  //                               'Track_Vehicle'.tr(),
  //                               style: TextStyle(
  //                                 color: ColorManager.blue,
  //                                 fontSize: 14,
  //                                 fontWeight: FontWeight.w600,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     Row(
  //                       children: [
  //                         IconButton(
  //                           icon: Image.asset(
  //                             'assets/images/png/chat.png',
  //                             width: 42,
  //                             height: 42,
  //                             color: ColorManager.blue,
  //                           ),
  //                           onPressed: () {
  //                             Navigator.push(
  //                               context,
  //                               MaterialPageRoute(
  //                                 builder:
  //                                     (context) => const ChatDriverScreen(),
  //                               ),
  //                             );
  //                           },
  //                         ),
  //                         const SizedBox(width: 10),
  //                         IconButton(
  //                           icon: Image.asset(
  //                             'assets/images/png/dial.png',
  //                             width: 42,
  //                             height: 42,
  //                           ),
  //                           onPressed: () async {
  //                             final Uri launchUri = Uri(
  //                               scheme: 'tel',
  //                               path: _driverPhoneNumber,
  //                             );
  //                             if (await canLaunchUrl(launchUri)) {
  //                               await launchUrl(launchUri);
  //                             } else {
  //                               ScaffoldMessenger.of(context).showSnackBar(
  //                                 const SnackBar(
  //                                   content: Text(
  //                                     'Could not launch phone dialer.',
  //                                   ),
  //                                 ),
  //                               );
  //                             }
  //                           },
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 20),
  //
  //
  //                 if (_isUniDriverOnWayExpanded)
  //                   Padding(
  //                     padding: const EdgeInsets.only(top: 10.0),
  //                     child: Column(
  //                       children: [
  //                         const Divider(
  //                           height: 20,
  //                           thickness: 1,
  //                           indent: 20,
  //                           endIndent: 20,
  //                           color: ColorManager.divider,
  //                         ),
  //                         Text(
  //                           'Wish_to_reschedule_or_Cancel_this_upcoming_ride'.tr(),
  //                           style: TextStyle(
  //                             fontWeight: FontWeight.w600,
  //                             fontSize: 14,
  //                           ),
  //                           textAlign: TextAlign.center,
  //                         ),
  //                         const SizedBox(height: 10),
  //                         Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                           children: [
  //                             ElevatedButton(
  //                               onPressed: () {
  //                                 _showRescheduleBottomSheet(context);
  //                               },
  //                               style: ElevatedButton.styleFrom(
  //                                 minimumSize: const Size(126, 45),
  //                                 backgroundColor: ColorManager.darkGray,
  //                                 foregroundColor: ColorManager.white,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(15),
  //                                 ),
  //                               ),
  //                               child: Text(
  //                                 'Reschedule'.tr(),
  //                                 style: const TextStyle(fontSize: 16),
  //                               ),
  //                             ),
  //                             OutlinedButton(
  //                               onPressed: () {
  //                                 _showCancelRideBottomSheet(context);
  //                               },
  //                               style: OutlinedButton.styleFrom(
  //                                 minimumSize: const Size(126, 45),
  //                                 side: const BorderSide(
  //                                   color: Color(0xFF9E9E9E),
  //                                 ),
  //                                 foregroundColor: const Color(0xFF2C3E50),
  //                                 backgroundColor: ColorManager.transparent,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(15),
  //                                 ),
  //                               ),
  //                               child: Text(
  //                                 'Cancel'.tr(),
  //                                 style: const TextStyle(fontSize: 16),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  ////////////////////////////////////////////////////////////////////////////////////////////



  // Widget _buildSchoolBusOnWaySection() {
  //   return GestureDetector(
  //     onTap: () {
  //       setState(() {
  //         _isSchoolBusOnWayExpanded = !_isSchoolBusOnWayExpanded;
  //       });
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
  //       decoration: BoxDecoration(
  //         color: Colors.blue.shade50,
  //         borderRadius: BorderRadius.circular(15.0),
  //       ),
  //       child: Column(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 10.0),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Flexible(
  //                   child: Text.rich(
  //                     TextSpan(
  //                       children: [
  //                         TextSpan(
  //                           text: 'School_Bus'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w400,
  //                             color: ColorManager.blue,
  //                           ),
  //                         ),
  //                         TextSpan(
  //                           text: 'is_on_his_way'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w700,
  //                             color: ColorManager.blue,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '4_mins'.tr(),
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: ColorManager.blue,
  //                       ),
  //                     ),
  //                     Icon(
  //                       _isSchoolBusOnWayExpanded
  //                           ? Icons.keyboard_arrow_up
  //                           : Icons.keyboard_arrow_down,
  //                       color: Colors.black,
  //                       size: 20,
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.symmetric(
  //               horizontal: 10.0,
  //               vertical: 10,
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const SizedBox(height: 10),
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             children: [
  //                               const SizedBox(width: 8),
  //                               Expanded(
  //                                 child: DottedLine(
  //                                   dashLength: 4.0,
  //                                   dashGapLength: 2.0,
  //                                   lineThickness: 2.0,
  //                                   dashColor: ColorManager.black,
  //                                 ),
  //                               ),
  //                               Padding(
  //                                 padding: const EdgeInsets.only(left: 1.0),
  //                                 child: Icon(
  //                                   Icons.circle_outlined,
  //                                   color: ColorManager.blue,
  //                                   size: 10,
  //                                 ),
  //                               ),
  //                               Expanded(
  //                                 child: DottedLine(
  //                                   dashLength: 4.0,
  //                                   dashGapLength: 2.0,
  //                                   lineThickness: 2.0,
  //                                   dashColor: ColorManager.black,
  //                                 ),
  //                               ),
  //                               Icon(
  //                                 Icons.circle,
  //                                 color: ColorManager.blue,
  //                                 size: 8,
  //                               ),
  //                             ],
  //                           ),
  //                           Padding(
  //                             padding: const EdgeInsets.symmetric(
  //                               horizontal: 20,
  //                             ),
  //                             child: Row(
  //                               mainAxisAlignment:
  //                               MainAxisAlignment.spaceBetween,
  //                               children: [
  //                                 Text(
  //                                   'Pick_Up'.tr(),
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: ColorManager.darkGray,
  //                                   ),
  //                                 ),
  //                                 Text(
  //                                   'Drop_Off'.tr(),
  //                                   style: TextStyle(
  //                                     fontSize: 12,
  //                                     color: ColorManager.darkGray,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 25),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           'Mohamed_Rezk'.tr(),
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w600,
  //                             color: ColorManager.darkGray,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 4),
  //                         Text(
  //                           'School Bus ID: SB-789',
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w300,
  //                             color: ColorManager.darkGray,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                     const Text(
  //                       'أ ب ج 1234',
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.bold,
  //                         color: Colors.black,
  //                         fontFamily: 'ArabicFont',
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 20),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     GestureDetector(
  //                       onTap: () {
  //                         Navigator.pushNamed(context, Routes.TrackRouteUniBus);
  //                         debugPrint('Track Vehicle tapped');
  //                       },
  //                       child: Row(
  //                         mainAxisAlignment: MainAxisAlignment.start,
  //                         children: [
  //                           Image.asset(
  //                             'assets/images/png/map-pin.png',
  //                             color: ColorManager.blue,
  //                             width: 18,
  //                             height: 20,
  //                           ),
  //                           const SizedBox(width: 5),
  //                           Container(
  //                             padding: const EdgeInsets.symmetric(vertical: 8),
  //                             decoration: BoxDecoration(
  //                               border: Border(
  //                                 bottom: BorderSide(
  //                                   color: ColorManager.blue,
  //                                   width: 2,
  //                                 ),
  //                               ),
  //                             ),
  //                             child: Text(
  //                               'Track_Vehicle'.tr(),
  //                               style: TextStyle(
  //                                 color: ColorManager.blue,
  //                                 fontSize: 14,
  //                                 fontWeight: FontWeight.w600,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     Row(
  //                       children: [
  //                         IconButton(
  //                           icon: Image.asset(
  //                             'assets/images/png/chat.png',
  //                             width: 42,
  //                             height: 42,
  //                             color: ColorManager.blue,
  //                           ),
  //                           onPressed: () {
  //                             Navigator.push(
  //                               context,
  //                               MaterialPageRoute(
  //                                 builder:
  //                                     (context) => const ChatDriverScreen(),
  //                               ),
  //                             );
  //                           },
  //                         ),
  //                         const SizedBox(width: 10),
  //                         IconButton(
  //                           icon: Image.asset(
  //                             'assets/images/png/dial.png',
  //                             width: 42,
  //                             height: 42,
  //                           ),
  //                           onPressed: () async {
  //                             final Uri launchUri = Uri(
  //                               scheme: 'tel',
  //                               path: _driverPhoneNumber,
  //                             );
  //                             if (await canLaunchUrl(launchUri)) {
  //                               await launchUrl(launchUri);
  //                             } else {
  //                               ScaffoldMessenger.of(context).showSnackBar(
  //                                 const SnackBar(
  //                                   content: Text(
  //                                     'Could not launch phone dialer.',
  //                                   ),
  //                                 ),
  //                               );
  //                             }
  //                           },
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 20),
  //                 const Divider(
  //                   height: 1,
  //                   thickness: 2,
  //                   color: ColorManager.divider,
  //                 ),
  //                 const SizedBox(height: 20),
  //                 if (_isSchoolBusOnWayExpanded)
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       ElevatedButton(
  //                         onPressed: () {
  //                           _showPickDropBottomSheet(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           minimumSize: const Size(126, 45),
  //                           backgroundColor: ColorManager.darkGray,
  //                           foregroundColor: ColorManager.white,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(15),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           'Cancel'.tr(),
  //                           style: const TextStyle(fontSize: 16),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }


  Widget _buildServicesSection(
      AsyncValue<user_model.User> userProfileAsyncValue,
      ) {
    final screenHeight = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Text(
              'Services'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ColorManager.darkGray,
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          userProfileAsyncValue.when(
            data: (user) {
              final subscriptions = user.subscriptions;
              return Column(
                children: [
                  _buildServiceCard(
                    context,
                    title: 'Private_Car'.tr(),
                    imagePath: 'assets/images/png/privateCar.png',
                    count: subscriptions.privateCar,
                    onTap: () {
                      if (subscriptions.privateCar > 0) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => const PrivateSubscriptionScreen(),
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
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildServiceCard(
                    context,
                    title: 'University_Bus'.tr(),
                    imagePath: 'assets/images/png/universityBus.png',
                    count: subscriptions.universityBus,
                    onTap: () {
                      if (subscriptions.universityBus > 0) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => const UniversitySubscriptionScreen(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => const UniversityBusServiceScreen(),
                          ),
                        );
                      }
                    },
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  // if (subscriptions.schoolBus >= 1)
                  _buildServiceCard(
                      context,
                      title: 'School_Bus'.tr(),
                      imagePath: 'assets/images/png/schoolBus.png',
                      count: subscriptions.schoolBus,
                      onTap: () {

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>SchoolBusTrackingScreen(),
                          ),
                        );
                      }

                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
      BuildContext context, {
        required String title,
        required String imagePath,
        required int count,
        required VoidCallback onTap,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 70,
        decoration: BoxDecoration(
          color: ColorManager.lightBlue1,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Expanded(
                flex: 7,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: ColorManager.darkGray,
                    overflow: TextOverflow.ellipsis, // Add this to handle long titles
                  ),
                ),
              ),
              const SizedBox(width: 8),

              Expanded(
                flex: 7,
                child: Text(
                  '$count  ${'Active_Subscriptions'.tr()}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios,
                color: ColorManager.darkGray,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}