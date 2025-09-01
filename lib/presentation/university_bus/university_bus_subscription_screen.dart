import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/university_bus/payment-content.dart';
import 'package:tawsilii/presentation/university_bus/route_pick_up_point_confirmation.dart';
import 'package:tawsilii/presentation/university_bus/route_time_confirmation/customized_route_time_confirmation.dart';
import 'package:tawsilii/presentation/university_bus/route_time_confirmation/route_time_confirmation.dart';
import 'package:tawsilii/presentation/university_bus/subscription_plan_University_Bus.dart';
import 'package:tawsilii/presentation/university_bus/API/route-api-service.dart';

import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Home/Home_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../complaint/support/support_screen.dart';
import '../privateCar/API/API_service.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import '../resources/color_manager.dart';
import 'API/package-API.dart';
import 'Days&Destination.dart';
import 'active_university_bus_subscription/models.dart';
import 'final_confirmation_content_university-bus.dart';


class UniversityBusServiceScreen extends StatefulWidget {
  const UniversityBusServiceScreen({super.key});
  @override
  _UniversityBusServiceScreenState createState() => _UniversityBusServiceScreenState();
}

class _UniversityBusServiceScreenState extends State<UniversityBusServiceScreen> {
  bool _isSubscriptionPlanExpanded = false;
  bool _isDaysDestinationExpanded = false;
  bool _isRouteTimeConfirmationExpanded = false;
  bool _isCustomizingRouteTime = false;
  bool _isRoutePickUpPointConfirmationExpanded = false;
  bool _isPaymentExpanded = false;
  bool _isFinalConfirmationExpanded = false;

  bool _isSubscriptionPlanCompleted = false;
  bool _isDaysDestinationCompleted = false;
  bool _isRouteTimeConfirmationComplete = false;

  bool _isRoutePickUpPointConfirmationCompleted = false;
  bool _isPaymentCompleted = false;
  bool _isFinalConfirmationCompleted = false;

  bool _hideUIElements = false;

  String _pickUpAddress = '';
  String _dropOffAddress = '';
  String _pickUpTime = '';
  String _dropOffTime = '';
  List<String> _selectedDaysPerWeek = [];
  int? _selectedRoute;

  double? _pickUpLat;
  double? _pickUpLng;
  double? _dropOffLat;
  double? _dropOffLng;

  List<Point> _selectedRoutePoints = [];

  int? _packageId;
  List<Package>? _availablePackages;

  Future<UniSubscription>? _subscriptionFuture;
  final ApiServiceDetails _apiService = ApiServiceDetails();
  final UniversityBusApiService _universityBusApiService = UniversityBusApiService();

  // MODIFICATION: Changed _selectedIndex to _currentIndex and set it to 1
  int _currentIndex = 0;

  final ScrollController _scrollController = ScrollController();

  int? _departureRouteId;
  int? _departurePickUpId;
  int? _departureDropOffId;
  int? _returnRouteId;
  int? _returnPickUpId;
  int? _returnDropOffId;

  Map<String, String> _departureSchedule = {};
  Map<String, String> _returnSchedule = {};


  @override
  void initState() {
    super.initState();
    _fetchPackages();
  }

  Future<void> _fetchPackages() async {
    try {
      final packages = await _universityBusApiService.fetchPackages();
      setState(() {
        _availablePackages = packages;
        if (packages.isNotEmpty) {
          _packageId = packages.first.id;
        }
      });
      print('Fetched packages: ${_availablePackages?.length}');
    } catch (e) {
      print('Error fetching packages: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load package data: $e')),
      );
    }
  }


  void _onItemTapped(int index) {

    if (index == _currentIndex) {
      return;
    }


    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 1:

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileSideMenu()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const NotificationScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SupportPage()),
        );
        break;
      case 4:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HistoricalDataScreen()),
        );
      default:
      // Handle any other cases or do nothing
    }
  }

  void _onCustomizeRouteTime(int? selectedRoute, String pickUpAddress, List<String> selectedDays){
    setState(() {
      _isCustomizingRouteTime = true;
      _isRouteTimeConfirmationExpanded = true;
      _isRoutePickUpPointConfirmationExpanded = false;
      _isPaymentExpanded = false;
      _isFinalConfirmationExpanded = false;
    });
  }

  void _goToDaysDestination({
    required int selectedSubscriptionId,
    String? subscriptionPlanName,
    List<Map<String, String>>? selectedFrequency
  }) {
    setState(() {
      _isSubscriptionPlanCompleted = true;
      _isDaysDestinationExpanded = true;
      _isPaymentExpanded = false;
      _isRoutePickUpPointConfirmationExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isFinalConfirmationExpanded = false;
      _hideUIElements = false;
      _isCustomizingRouteTime = false;
      _packageId = selectedSubscriptionId;
      print('Selected Package ID: $_packageId');
    });

  }


  void _changeDaysDestination() {
    setState(() {
      _isDaysDestinationExpanded = true;
      _isRouteTimeConfirmationExpanded = false;
      _isRoutePickUpPointConfirmationExpanded = false;
      _isPaymentExpanded = false;
      _isFinalConfirmationExpanded = false;
      _hideUIElements = false;
      _isRouteTimeConfirmationComplete = false;
      _isCustomizingRouteTime = false;
    });
    _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }



  void _goToPayment() {
    setState(() {
      _isRoutePickUpPointConfirmationCompleted = true;
      _isPaymentExpanded = true;
      _isRoutePickUpPointConfirmationExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isFinalConfirmationExpanded = false;
      _hideUIElements = false;
    });
  }

  void _goToFinalConfirmation(UniSubscription subscription) {
    setState(() {
      _isPaymentCompleted = true;
      _isFinalConfirmationExpanded = true;
      _isPaymentExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isRoutePickUpPointConfirmationExpanded = false;
      _subscriptionFuture = Future.value(subscription);
      _hideUIElements = false;
    });
  }

  void _onFinalConfirmationDone() {
    setState(() {
      _isFinalConfirmationExpanded = false;
      _isFinalConfirmationCompleted = true;
      _hideUIElements = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title:  Text(
          'University_Bus_Service'.tr(),
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 20.0,bottom: 20,),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_hideUIElements) _buildInfoCard(),
            const SizedBox(height: 20.0),

            _buildServiceStep(
              title: 'Subscription_Plan'.tr(),
              isExpanded: _isSubscriptionPlanExpanded,
              isCompleted: _isSubscriptionPlanCompleted,
              onTap: () {
                setState(() {

                  if (!_isSubscriptionPlanExpanded) {
                    _isSubscriptionPlanExpanded = true;
                    _isDaysDestinationExpanded = false;
                    _isRouteTimeConfirmationExpanded = false;
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  _hideUIElements = _isSubscriptionPlanExpanded || _isSubscriptionPlanCompleted;
                });
              },
              onArrowTap: () {
                setState(() {
                  _isSubscriptionPlanExpanded = !_isSubscriptionPlanExpanded;
                  _hideUIElements = _isSubscriptionPlanExpanded || _isSubscriptionPlanCompleted;
                });
              },
              content: SubscriptionPlanUniversityBusContent(
                onNext: _goToDaysDestination,
                packages: _availablePackages,
              ),
            ),

            const SizedBox(height: 7.0),

            _buildServiceStep(
              title: 'Days & Destination',
              isExpanded: _isDaysDestinationExpanded,
              isCompleted: _isDaysDestinationCompleted,
              onTap: _isSubscriptionPlanCompleted
                  ? () {
                setState(() {
                  if (!_isDaysDestinationExpanded) {
                    _isDaysDestinationExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isRouteTimeConfirmationExpanded = false;
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  _hideUIElements = false;
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete the Subscription Plan step first.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              onArrowTap: () {
                setState(() {
                  _isDaysDestinationExpanded = !_isDaysDestinationExpanded;
                });
              },
              content: DaysDestinationContent(onNext: ({
                required String pickUpAddress,
                required String dropOffAddress,
                required double pickUpLat,
                required double pickUpLng,
                required double dropOffLat,
                required double dropOffLng,
                required String pickUpTime,
                required String dropOffTime,
                required List<String> selectedDaysPerWeek,
              }) {
                setState(() {
                  _isDaysDestinationCompleted = true;
                  _isRouteTimeConfirmationExpanded = true;
                  _isDaysDestinationExpanded = false;


                  _pickUpAddress = pickUpAddress;
                  _dropOffAddress = dropOffAddress;
                  _pickUpTime = pickUpTime;
                  _dropOffTime = dropOffTime;
                  _selectedDaysPerWeek = selectedDaysPerWeek;

                  _pickUpLat = pickUpLat;
                  _pickUpLng = pickUpLng;
                  _dropOffLat = dropOffLat;
                  _dropOffLng = dropOffLng;
                });
              }),
            ),
            const SizedBox(height: 7.0),

            _buildServiceStep(

              title: 'Route & Time Confirmation',
              isExpanded: _isRouteTimeConfirmationExpanded,
              isCompleted: _isRouteTimeConfirmationComplete,
              onTap: _isDaysDestinationCompleted
                  ? () {
                setState(() {
                  if (!_isRouteTimeConfirmationExpanded) {
                    _isRouteTimeConfirmationExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isDaysDestinationExpanded = false;
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  _hideUIElements = false;
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete the Days & Destination step first.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              onArrowTap: () {
                setState(() {
                  _isRouteTimeConfirmationExpanded = !_isRouteTimeConfirmationExpanded;
                });
              },
              content: _isCustomizingRouteTime
                  ? CustomizedRouteTimeConfirmationContent(
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                onChangeDestination: _changeDaysDestination,
                onNext: (List<Point> points) {
                  setState(() {
                    _isRouteTimeConfirmationComplete = true;
                    _isRoutePickUpPointConfirmationExpanded = true;
                    _isRouteTimeConfirmationExpanded = false;
                    _isCustomizingRouteTime = false;
                    _selectedRoutePoints = points;
                  });
                },
                selectedDaysPerWeek: _selectedDaysPerWeek,
                selectedRoute: _selectedRoute,
              )
                  : RouteTimeConfirmationContent(
                onNext: (Map<String, Object> data) {
                  setState(() {
                    _isRouteTimeConfirmationComplete = true;
                    _isRoutePickUpPointConfirmationExpanded = true;
                    _isRouteTimeConfirmationExpanded = false;
                    _isCustomizingRouteTime = false;

                    _departureRouteId = data['departureRouteId'] as int?;
                    _departurePickUpId = data['departurePickUpId'] as int?;
                    _departureDropOffId = data['departureDropOffId'] as int?;
                    _returnRouteId = data['returnRouteId'] as int?;
                    _returnPickUpId = data['returnPickUpId'] as int?;
                    _returnDropOffId = data['returnDropOffId'] as int?;

                    _departureSchedule = data['departureSchedule'] as Map<String, String>;
                    _returnSchedule = data['returnSchedule'] as Map<String, String>;
                    _selectedRoutePoints = data['points'] as List<Point>;

                  });
                },
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                onChangeDestination: _changeDaysDestination,
                onCustomize: (int? selectedRoute, String pickUpAddress, List<String> selectedDays) {
                  setState(() {
                    _isCustomizingRouteTime = true;
                    _selectedRoute = selectedRoute;
                  });
                },
                selectedDaysPerWeek: _selectedDaysPerWeek,
                pickUpLat: _pickUpLat ?? 0.0,
                pickUpLng: _pickUpLng ?? 0.0,
                dropOffLat: _dropOffLat ?? 0.0,
                dropOffLng: _dropOffLng ?? 0.0,
              ),
            ),
            const SizedBox(height: 7.0),


            _buildServiceStep(
              title: 'Route Pick-Up Point Confirmation',
              isExpanded: _isRoutePickUpPointConfirmationExpanded,
              isCompleted: _isRoutePickUpPointConfirmationCompleted,
              onTap: _isSubscriptionPlanCompleted && _isDaysDestinationCompleted && _isRouteTimeConfirmationComplete
                  ? () {
                setState(() {
                  if (!_isRoutePickUpPointConfirmationExpanded) {
                    _isRoutePickUpPointConfirmationExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isDaysDestinationExpanded = false;
                    _isRouteTimeConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  _hideUIElements = false;
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete the previous steps first.'),
                    duration: Duration(seconds: 2),
                  ),


                );
              },
              onArrowTap: () {
                setState(() {
                  _isRoutePickUpPointConfirmationExpanded = !_isRoutePickUpPointConfirmationExpanded;
                });
              },
              content: RoutePickUpPointConfirmationContent(
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                pickUpTime: _pickUpTime,
                dropOffTime: _dropOffTime,
                selectedDaysPerWeek: _selectedDaysPerWeek,
                onConfirm: _goToPayment,
                points: _selectedRoutePoints,
              ),
            ),
            const SizedBox(height: 7.0),
            _buildServiceStep(
              title: 'Payment',
              isExpanded: _isPaymentExpanded,
              isCompleted: _isPaymentCompleted,
              onTap: _isRoutePickUpPointConfirmationCompleted
                  ? () {
                setState(() {
                  if (!_isPaymentExpanded) {
                    _isPaymentExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isDaysDestinationExpanded = false;
                    _isRouteTimeConfirmationExpanded = false;
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  _hideUIElements = false;
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete the Payment step first.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              onArrowTap: () {
                setState(() {
                  _isPaymentExpanded = !_isPaymentExpanded;
                });
              },

              content: UniversityBusPaymentContent(
                onPayNow: _goToFinalConfirmation,
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                pickUpLat: _pickUpLat ?? 0,
                pickUpLng: _pickUpLng ?? 0,
                dropOffLat: _dropOffLat ?? 0,
                dropOffLng: _dropOffLng ?? 0,
                selectedDaysOfWeek: _selectedDaysPerWeek,
                packageId: _packageId ?? 0,
                departureRouteId: _departureRouteId ?? 0,
                departurePickUpId: _departurePickUpId ?? 0,
                departureDropOffId: _departureDropOffId ?? 0,
                returnRouteId: _returnRouteId ?? 0,
                returnPickUpId: _returnPickUpId ?? 0,
                returnDropOffId: _returnDropOffId ?? 0,

                departureSchedule: _departureSchedule,
                returnSchedule: _returnSchedule, departureTime: _pickUpTime, returnTime: _dropOffTime,
              ),
            ),

            const SizedBox(height: 7.0),
            _buildServiceStep(
              title: 'Final Confirmation',
              isExpanded: _isFinalConfirmationExpanded,
              isCompleted: _isFinalConfirmationCompleted,
              onTap: _isPaymentCompleted
                  ? () {
                setState(() {
                  if (!_isFinalConfirmationExpanded) {
                    _isFinalConfirmationExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isDaysDestinationExpanded = false;
                    _isRouteTimeConfirmationExpanded = false;
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                  }
                  _hideUIElements = false;
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete the Payment step first.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              onArrowTap: () {
                setState(() {
                  _isFinalConfirmationExpanded = !_isFinalConfirmationExpanded;
                });
              },

              content: _isFinalConfirmationExpanded && _subscriptionFuture != null
                  ? FutureBuilder<UniSubscription>(
                future: _subscriptionFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error loading subscription: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    return FinalConfirmationContentUniversityBus(
                      subscription: snapshot.data!,
                      onDone: _onFinalConfirmationDone,
                    );
                  } else {
                    return const Center(child: Text('No subscription data available.'));
                  }
                },
              )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 100.0),

          ],

        ),
      ),



      bottomNavigationBar: _hideUIElements ? null : NavigationBottom(
        // MODIFICATION: Use _currentIndex here
        selectedIndex: _currentIndex,
        onItemTapped: _onItemTapped,
      ),
      extendBody: true,
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/png/schedule_subscription.png',
            width: 40,
            height: 40,
            color: ColorManager.black,
          ),
          const SizedBox(width: 15.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'For_an_easy_booking_process'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'Continue_with_the_following_steps'.tr(),
                  style:  TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceStep({
    required String title,
    required bool isExpanded,
    required bool isCompleted,
    required VoidCallback onTap,
    required VoidCallback onArrowTap,
    required Widget content,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
      decoration: BoxDecoration(
        gradient: isExpanded
            ? const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.5],
          colors: [Colors.white, Color(0xFFD1E4FC)],
        )
            : null,
        color: isExpanded ? null : ColorManager.BlueNotification,
        borderRadius: BorderRadius.circular(25.0),
      ),
      child: isExpanded
          ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onTap,
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompleted ? Colors.blue : Colors.white,
                        ),
                        child: isCompleted
                            ? const Center(
                          child: Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.white,
                          ),
                        )
                            : const Center(
                          child: Icon(
                            Icons.circle,
                            size: 25,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15.0),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: onArrowTap,
                child: Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: ColorManager.black,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.only(left: 10.0),
            child: content,
          ),
        ],
      ) : SizedBox(
        height: 45,
        child: GestureDetector(
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted ? Colors.blue : Colors.white,
                      ),
                      child: isCompleted
                          ? const Center(
                        child: Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        ),
                      )
                          : const Center(
                        child: Icon(
                          Icons.circle,
                          size: 25,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15.0),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: Colors.grey[600],
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}