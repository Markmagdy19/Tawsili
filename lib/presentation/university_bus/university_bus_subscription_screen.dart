import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/subscribe_plan.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../privateCar/PrivateCar_subscription/final_confirmation_content.dart';
import '../privateCar/PrivateCar_subscription/location_confirmation.dart';
import '../privateCar/PrivateCar_subscription/payment_content.dart';
import '../privateCar/PrivateCar_subscription/success_screen.dart';
import '../privateCar/Subscription_private_car_package/API_service.dart';
import '../privateCar/Subscription_private_car_package/models.dart';
import '../resources/color_manager.dart';



class UniversityBusSubscriptionScreen extends StatefulWidget {
  const UniversityBusSubscriptionScreen({super.key});

  @override
  _UniversityBusSubscriptionScreenState createState() => _UniversityBusSubscriptionScreenState();
}

class _UniversityBusSubscriptionScreenState extends State<UniversityBusSubscriptionScreen> {
  bool _isSubscriptionPlanExpanded = true;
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
      _subscriptionFuture = _apiService.fetchSubscriptionDetails() as Future<Subscription>?;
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
        MaterialPageRoute(builder: (context) => const SuccessScreen()),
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
          'University Bus Service',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20.0),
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
                  _isSubscriptionPlanExpanded = !_isSubscriptionPlanExpanded;
                  _isLocationConfirmationExpanded = false;
                  _isPaymentExpanded = false;
                  _isFinalConfirmationExpanded = false;
                });
              },
              content: SubscriptionPlanContent(onNext: _goToLocationConfirmation),
            ),
            const SizedBox(height: 15.0),
            _buildServiceStep(
              title: 'Location & Route Confirmation',
              isExpanded: _isLocationConfirmationExpanded,
              isCompleted: _isLocationConfirmationCompleted,
              onTap: _isSubscriptionPlanCompleted
                  ? () {
                setState(() {
                  _isLocationConfirmationExpanded = !_isLocationConfirmationExpanded;
                  _isSubscriptionPlanExpanded = false;
                  _isPaymentExpanded = false;
                  _isFinalConfirmationExpanded = false;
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
              content: LocationConfirmationContent(
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                pickUpTime: _pickUpTime,
                dropOffTime: _dropOffTime,
                selectedDaysPerWeek: _selectedDaysPerWeek,
                onConfirm: _goToPayment,
              ),
            ),
            const SizedBox(height: 15.0),


            const SizedBox(height: 20.0),
            _buildServiceStep(
              title: 'Route pick up Point Confirmation',
              isExpanded: _isSubscriptionPlanExpanded,
              isCompleted: _isSubscriptionPlanCompleted,
              onTap: () {
                setState(() {
                  _isSubscriptionPlanExpanded = !_isSubscriptionPlanExpanded;
                  _isLocationConfirmationExpanded = false;
                  _isPaymentExpanded = false;
                  _isFinalConfirmationExpanded = false;
                });
              },
              content: SubscriptionPlanContent(onNext: _goToLocationConfirmation),
            ),


            const SizedBox(height: 15.0),


            _buildServiceStep(
              title: 'Payment',
              isExpanded: _isPaymentExpanded,
              isCompleted: _isPaymentCompleted,
              onTap: _isLocationConfirmationCompleted
                  ? () {
                setState(() {
                  _isPaymentExpanded = !_isPaymentExpanded;
                  _isSubscriptionPlanExpanded = false;
                  _isLocationConfirmationExpanded = false;
                  _isFinalConfirmationExpanded = false;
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
              content: PaymentContent(onPayNow: _goToFinalConfirmation),
            ),
            const SizedBox(height: 15.0),
            _buildServiceStep(
              title: 'Final Confirmation',
              isExpanded: _isFinalConfirmationExpanded,
              isCompleted: _isFinalConfirmationCompleted,
              onTap: _isPaymentCompleted
                  ? () {
                setState(() {
                  _isFinalConfirmationExpanded = !_isFinalConfirmationExpanded;
                  _isSubscriptionPlanExpanded = false;
                  _isLocationConfirmationExpanded = false;
                  _isPaymentExpanded = false;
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
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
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
    required VoidCallback onTap,
    required Widget content,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Column(
          children: [
            Row(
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
                          border: Border.all(
                            color: isCompleted ? Colors.blue : (isExpanded ? Colors.blue : Colors.grey.shade400),
                            width: 2,
                          ),
                          color: isCompleted ? Colors.blue : Colors.transparent,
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
                            ? const Center(
                          child: Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.blue,
                          ),
                        )
                            : null),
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
            if (isExpanded) ...[
              const SizedBox(height: 10.0),
              Container(
                alignment: Alignment.topLeft,
                padding: const EdgeInsets.only(left: 40.0),
                child: content,
              ),
            ],
          ],
        ),
      ),
    );
  }
}