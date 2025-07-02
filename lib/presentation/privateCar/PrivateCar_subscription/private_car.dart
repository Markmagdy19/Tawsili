import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';
import '../../Home/Home_screen.dart';
import '../../base/Navigation_Bottom/navigation_bottom.dart';
import '../../resources/color_manager.dart';
import '../Subscription_private_car_package/API_service.dart';
import '../Subscription_private_car_package/models.dart';
import 'final_confirmation_content.dart';
import 'location_confirmation.dart';
import 'payment_content.dart';
import 'success_screen.dart';


class PrivateCarServiceScreen extends StatefulWidget {
  const PrivateCarServiceScreen({super.key});
  @override
  _PrivateCarServiceScreenState createState() => _PrivateCarServiceScreenState();
}

class _PrivateCarServiceScreenState extends State<PrivateCarServiceScreen> {
  bool _isSubscriptionPlanExpanded = false;
  bool _isLocationConfirmationExpanded = false;
  bool _isPaymentExpanded = false;
  bool _isFinalConfirmationExpanded = false;

  bool _isSubscriptionPlanCompleted = false;
  bool _isLocationConfirmationCompleted = false;
  bool _isPaymentCompleted = false;
  bool _isFinalConfirmationCompleted = false;


  String _pickUpAddress = '';
  String _dropOffAddress = '';
  String _pickUpTime = '';
  String _dropOffTime = '';
  List<Map<String, String>> _selectedDaysPerWeek = [];

  Future<Subscription>? _subscriptionFuture;
  final ApiServiceDetails _apiService = ApiServiceDetails();

  int _selectedIndex = 0;


  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _goToLocationConfirmation({
    required String pickUpAddress,
    required String dropOffAddress,
    required String pickUpTime,
    required String dropOffTime,
    required List<Map<String, String>> selectedDaysPerWeek,
  }) {
    setState(() {
      _pickUpAddress = pickUpAddress;
      _dropOffAddress = dropOffAddress;
      _pickUpTime = pickUpTime;
      _dropOffTime = dropOffTime;
      _selectedDaysPerWeek = selectedDaysPerWeek;

      _isSubscriptionPlanCompleted = true;
      _isLocationConfirmationExpanded = true;
      _isSubscriptionPlanExpanded = false;
      _isPaymentExpanded = false;
      _isFinalConfirmationExpanded = false;
    });
  }

  void _goToPayment() {
    setState(() {
      _isLocationConfirmationCompleted = true;
      _isPaymentExpanded = true;
      _isLocationConfirmationExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isFinalConfirmationExpanded = false;
    });
  }

  void _goToFinalConfirmation() {
    setState(() {
      _isPaymentCompleted = true;
      _isFinalConfirmationExpanded = true;
      _isPaymentExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isLocationConfirmationExpanded = false;
      // --- New: Fetch subscription data when entering final confirmation ---
      _subscriptionFuture = _apiService.fetchSubscriptionDetails();
      // --- End New ---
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
      // Navigate to SuccessScreen after animation completes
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
        title: const Text(
          'Private Car Service',
          style: TextStyle(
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
              title: 'Subscription Plan',
              isExpanded: _isSubscriptionPlanExpanded,
              isCompleted: _isSubscriptionPlanCompleted,
              onTap: () {
                setState(() {
                  // Only expand, don't collapse if not arrow.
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
              title: 'Location & schedule Confirmation',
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
                  const SnackBar(
                    content: Text('Please complete the Subscription Plan first.'),
                    duration: Duration(seconds: 2),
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
                dropOffAddress: _dropOffAddress,
                pickUpTime: _pickUpTime,
                dropOffTime: _dropOffTime,
                selectedDaysPerWeek: _selectedDaysPerWeek,
                onConfirm: _goToPayment,
              ),
            ),
            const SizedBox(height: 7.0),
            _buildServiceStep(
              title: 'Payment',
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
              content: PaymentContent(onPayNow: _goToFinalConfirmation),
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
                    _isLocationConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                  }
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
                  ? FutureBuilder<Subscription>(
                future: _subscriptionFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error loading subscription: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    return FinalConfirmationContent(
                      subscription: snapshot.data!,// Pass the fetched Subscription object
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



      bottomNavigationBar: NavigationBottom(
        selectedIndex: _selectedIndex,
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
                const Text(
                  'For an easy booking process,',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'Continue with the following steps!',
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
    required VoidCallback onTap, // This will be for the general tap to expand
    required VoidCallback onArrowTap, // This will be specifically for the arrow icon
    required Widget content,
  }) {
    return Container( // Changed from GestureDetector to Container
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
                child: GestureDetector( // Wrap the text and icon part in a GestureDetector
                  onTap: onTap, // This will be the general tap handler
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
                            : Center(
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
              GestureDetector( // Wrap the arrow icon in its own GestureDetector
                onTap: onArrowTap, // This will handle closing the expanded widget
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
            padding: const EdgeInsets.only(left: 40.0),
            child: content,
          ),
        ],
      ) : SizedBox(
        height: 45,
        child: GestureDetector( // Wrap the entire non-expanded row in a GestureDetector
          onTap: onTap, // This will handle expanding the widget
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