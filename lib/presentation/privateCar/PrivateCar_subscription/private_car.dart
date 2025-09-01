import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';
import '../../Historical Data & Reports/Historical_data_screen.dart';
import '../../Home/Home_screen.dart';
import '../../Notifications/Notification_screen.dart';
import '../../base/Navigation_Bottom/navigation_bottom.dart';
import '../../complaint/support/support_screen.dart';
import '../../profile_setup/profile_setup/profile_side_menu.dart';
import '../../resources/color_manager.dart';
import 'final_confirmation_content.dart';
import 'location_confirmation.dart';
import 'payment_content.dart';


class PrivateCarServiceScreen extends StatefulWidget {
  const PrivateCarServiceScreen({super.key});
  @override
  _PrivateCarServiceScreenState createState() => _PrivateCarServiceScreenState();
}

class _PrivateCarServiceScreenState extends State<PrivateCarServiceScreen> {
  bool _isSubscriptionPlanExpanded = false;
  bool _isLocationConfirmationExpanded = false;

  // This is the active index for the bottom navigation bar.
  int _currentIndex = 1;

  bool _isPaymentExpanded = false;
  bool _isFinalConfirmationExpanded = false;

  bool _isSubscriptionPlanCompleted = false;
  bool _isLocationConfirmationCompleted = false;
  bool _isPaymentCompleted = false;
  bool _isFinalConfirmationCompleted = false;


  String _pickUpAddress = '';
  double _pickUpLat = 0.0;
  double _pickUpLng = 0.0;
  String _dropOffAddress = '';
  double _dropOffLat = 0.0;
  double _dropOffLng = 0.0;
  String _pickUpTime = '';
  String _dropOffTime = '';
  List<String> _selectedDaysPerWeek = [];

  // Add state variables to hold the IDs
  String _pickUpID = '';
  String _dropOffID = '';

  // The _selectedIndex variable was unused, so it's been removed.
  final int _selectedPackageId = 1;
  String _subscriptionId = '';

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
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

    }
  }

  // Corrected method signature to accept pickUpID and dropOffID
  void _goToLocationConfirmation({
    required String pickUpAddress,
    required double pickUpLat,
    required double pickUpLng,
    required String dropOffAddress,
    required double dropOffLat,
    required double dropOffLng,
    required String pickUpTime,
    required String dropOffTime,
    required List<String> selectedDaysOfWeek,
    required String pickUpID,
    required String dropOffID,
  }) {
    setState(() {
      _pickUpAddress = pickUpAddress;
      _pickUpLat = pickUpLat;
      _pickUpLng = pickUpLng;
      _dropOffAddress = dropOffAddress;
      _dropOffLat = dropOffLat;
      _dropOffLng = dropOffLng;
      _pickUpTime = pickUpTime;
      _dropOffTime = dropOffTime;
      _selectedDaysPerWeek = selectedDaysOfWeek;
      _pickUpID = pickUpID;
      _dropOffID = dropOffID;

      _isSubscriptionPlanCompleted = true;
      _isLocationConfirmationExpanded = true;
      _isSubscriptionPlanExpanded = false;
      _isPaymentExpanded = false;
      _isFinalConfirmationExpanded = false;
    });
  }

  // Update this method to accept and store the IDs
  void _goToPayment({required String pickUpID, required String dropOffID}) {
    setState(() {
      _pickUpID = pickUpID;
      _dropOffID = dropOffID;
      _isLocationConfirmationCompleted = true;
      _isPaymentExpanded = true;
      _isLocationConfirmationExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isFinalConfirmationExpanded = false;
    });
  }

  void _goToFinalConfirmation({required String subscriptionId}) {
    setState(() {
      _subscriptionId = subscriptionId;
      _isPaymentCompleted = true;
      _isFinalConfirmationExpanded = true;
      _isPaymentExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isLocationConfirmationExpanded = false;
    });
  }

  void _onFinalConfirmationDone() {
    setState(() {
      _isFinalConfirmationExpanded = false;
      _isFinalConfirmationCompleted = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      Navigator.pushReplacement(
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
          'Private_Car_Service'.tr(),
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
            _buildInfoCard(),
            const SizedBox(height: 20.0),
            _buildServiceStep(
              title: 'Subscription_Plan'.tr(),
              isExpanded: _isSubscriptionPlanExpanded,
              isCompleted: _isSubscriptionPlanCompleted,
              onTap: () {
                setState(() {
                  if (!_isSubscriptionPlanExpanded) {
                    _isSubscriptionPlanExpanded = true;
                    _isLocationConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                });
              },
              onArrowTap: () {
                setState(() {
                  _isSubscriptionPlanExpanded = !_isSubscriptionPlanExpanded;
                });
              },
              content: SubscriptionPlanPrivateCarContent(onNext: _goToLocationConfirmation),
            ),
            const SizedBox(height: 7.0),
            _buildServiceStep(
              title: 'Location_schedule_Confirmation'.tr(),
              isExpanded: _isLocationConfirmationExpanded,
              isCompleted: _isLocationConfirmationCompleted,
              onTap: _isSubscriptionPlanCompleted
                  ? () {
                setState(() {
                  if (!_isLocationConfirmationExpanded) {
                    _isLocationConfirmationExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please complete the Subscription Plan first.'.tr()),
                    duration: const Duration(seconds: 2),
                  ),


                );
              },
              onArrowTap: () {
                setState(() {
                  _isLocationConfirmationExpanded = !_isLocationConfirmationExpanded;
                });
              },
              content: LocationConfirmationContent(
                pickUpAddress: _pickUpAddress,
                pickUpLat: _pickUpLat,
                pickUpLng: _pickUpLng,
                dropOffAddress: _dropOffAddress,
                dropOffLat: _dropOffLat,
                dropOffLng: _dropOffLng,
                pickUpTime: _pickUpTime,
                dropOffTime: _dropOffTime,
                selectedDaysPerWeek: _selectedDaysPerWeek,
                // Update onConfirm to pass the IDs
                onConfirm: ({required String pickUpID, required String dropOffID}) => _goToPayment(pickUpID: pickUpID, dropOffID: dropOffID),
                totalSubscriptionFees: 500, pickUpID: _pickUpID, dropOffID: _dropOffID,
              ),
            ),
            const SizedBox(height: 7.0),
            _buildServiceStep(
              title: 'Payment'.tr(),
              isExpanded: _isPaymentExpanded,
              isCompleted: _isPaymentCompleted,
              onTap: _isLocationConfirmationCompleted
                  ? () {
                setState(() {
                  if (!_isPaymentExpanded) {
                    _isPaymentExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isLocationConfirmationExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                });
              }
                  : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please complete the Location & schedule confirmation step first.'.tr()),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              onArrowTap: () {
                setState(() {
                  _isPaymentExpanded = !_isPaymentExpanded;
                });
              },
              content: PrivateCarPaymentContent(
                onPayNow: (newSubscriptionId) => _goToFinalConfirmation(subscriptionId: newSubscriptionId),
                pickUpAddress: _pickUpAddress,
                pickUpLat: _pickUpLat,
                pickUpLng: _pickUpLng,
                dropOffAddress: _dropOffAddress,
                dropOffLat: _dropOffLat,
                dropOffLng: _dropOffLng,
                pickUpTime: _pickUpTime,
                dropOffTime: _dropOffTime,
                selectedDaysOfWeek: _selectedDaysPerWeek,
                packageId: _selectedPackageId,

                pickUpID: _pickUpID,
                dropOffID: _dropOffID,
              ),
            ),
            const SizedBox(height: 7.0),
            _buildServiceStep(
              title: 'Final_Confirmation'.tr(),
              isExpanded: _isFinalConfirmationExpanded,
              isCompleted: _isFinalConfirmationCompleted,
              onTap: () {
                setState(() {
                  if (_isPaymentCompleted && !_isFinalConfirmationExpanded) {
                    _isFinalConfirmationExpanded = true;
                    _isSubscriptionPlanExpanded = false;
                    _isLocationConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                  } else if (!_isPaymentCompleted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please complete the Payment step first.'.tr()),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                });
              },

              onArrowTap: () {
                setState(() {
                  _isFinalConfirmationExpanded = !_isFinalConfirmationExpanded;
                });
              },
              content: _isFinalConfirmationExpanded
                  ? FinalConfirmationContent(
                subscriptionId: _subscriptionId,
                onDone: _onFinalConfirmationDone,
              )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 100.0),

          ],

        ),
      ),
      bottomNavigationBar: NavigationBottom(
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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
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
                      SizedBox(
                        width: 24,
                        height: 24,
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
                            size: 30,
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
                          : (isExpanded
                          ? null
                          : const Center(
                        child: Icon(
                          Icons.circle,
                          size: 30,
                          color: Colors.white,
                        ),
                      )),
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