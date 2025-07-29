import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/university_bus/payment-content.dart';
import 'package:tawsilii/presentation/university_bus/route_pick_up_point_confirmation.dart';
import 'package:tawsilii/presentation/university_bus/route_time_confirmation/customized_route_time_confirmation.dart';
import 'package:tawsilii/presentation/university_bus/route_time_confirmation/route_time_confirmation.dart';
import 'package:tawsilii/presentation/university_bus/subscription_plan_University_Bus.dart';

import '../Home/Home_screen.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../privateCar/Subscription_private_car_package/API_service.dart';
import '../privateCar/Subscription_private_car_package/models.dart';
import '../resources/color_manager.dart';
import 'API/package-API.dart';
import 'Days&Destination.dart';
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

  bool _hideUIElements = false; // New state variable

  String _pickUpAddress = '';
  String _dropOffAddress = '';
  String _pickUpTime = '';
  String _dropOffTime = '';
  List<String> _selectedDaysPerWeek = []; // Changed to List<String>
  int? _selectedRoute;

  // New state variables to hold latitude and longitude
  double? _pickUpLat;
  double? _pickUpLng;
  double? _dropOffLat;
  double? _dropOffLng;

  int? _packageId; // New state variable to hold the selected packageId
  List<Package>? _availablePackages; // New state variable to hold fetched packages

  Future<Subscription>? _subscriptionFuture;
  final ApiServiceDetails _apiService = ApiServiceDetails();
  final UniversityBusApiService _universityBusApiService = UniversityBusApiService(); // New API service instance

  int _selectedIndex = 0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchPackages(); // Call the new method to fetch packages
  }

  Future<void> _fetchPackages() async {
    try {
      final packages = await _universityBusApiService.fetchPackages();
      setState(() {
        _availablePackages = packages;
        // Optionally, pre-select the first package if available
        if (packages.isNotEmpty) {
          _packageId = packages.first.id;
        }
      });
      print('Fetched packages: ${_availablePackages?.length}'); // For debugging
    } catch (e) {
      print('Error fetching packages: $e');
      // Handle error, e.g., show a snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load package data: $e')),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onCustomizeRouteTime(int? selectedRoute, String pickUpAddress, List<String> selectedDays){ // Changed selectedDays to List<String>
    setState(() {
      _isCustomizingRouteTime = true;
      _isRouteTimeConfirmationExpanded = true; // Keep this expanded to show the customized content
      _isRoutePickUpPointConfirmationExpanded = false; // Close next steps
      _isPaymentExpanded = false;
      _isFinalConfirmationExpanded = false;
      // You might want to pass the selected route and other details to the CustomizedRouteTimeConfirmationContent
      // This is already being handled by the `content` property of _buildServiceStep for 'Route & Time Confirmation'.
    });
  }

  void _goToDaysDestination({
    required int selectedSubscriptionId, // Now required as it comes from selection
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
      _packageId = selectedSubscriptionId; // Store the selected subscription ID
      print('Selected Package ID: $_packageId'); // For debugging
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

  void _goToFinalConfirmation() {
    setState(() {
      _isPaymentCompleted = true;
      _isFinalConfirmationExpanded = true;
      _isPaymentExpanded = false;
      _isSubscriptionPlanExpanded = false;
      _isRoutePickUpPointConfirmationExpanded = false;
      _subscriptionFuture = _apiService.fetchSubscriptionDetails(_packageId.toString());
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
        title: const Text(
          'University Bus Service',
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
            if (!_hideUIElements) _buildInfoCard(), // Conditionally render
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
                    _isDaysDestinationExpanded = false; // Close others
                    _isRouteTimeConfirmationExpanded = false; // Close others
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  // Update _hideUIElements based on expanded and completed state
                  _hideUIElements = _isSubscriptionPlanExpanded || _isSubscriptionPlanCompleted;
                });
              },
              onArrowTap: () {
                setState(() {
                  _isSubscriptionPlanExpanded = !_isSubscriptionPlanExpanded;
                  // Update _hideUIElements when arrow is tapped
                  _hideUIElements = _isSubscriptionPlanExpanded || _isSubscriptionPlanCompleted;
                });
              },
              // Pass the fetched packages to the SubscriptionPlanUniversityBusContent
              content: SubscriptionPlanUniversityBusContent(
                onNext: _goToDaysDestination,
                packages: _availablePackages, // Pass the list of packages here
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
                    _isSubscriptionPlanExpanded = false; // Close others
                    _isRouteTimeConfirmationExpanded = false; // Close others
                    _isRoutePickUpPointConfirmationExpanded = false;
                    _isPaymentExpanded = false;
                    _isFinalConfirmationExpanded = false;
                  }
                  _hideUIElements = false; // Show UI elements when this step is expanded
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
                required double pickUpLat, // Added to receive latitude
                required double pickUpLng, // Added to receive longitude
                required double dropOffLat, // Added to receive latitude
                required double dropOffLng, // Added to receive longitude
                required String pickUpTime,
                required String dropOffTime,
                required List<String> selectedDaysPerWeek, // Changed type to List<String>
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

                  // Store the received lat/lng values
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
                  ? CustomizedRouteTimeConfirmationContent( // Display Customized content
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                onChangeDestination: _changeDaysDestination,
                onNext: () {
                  setState(() {
                    _isRouteTimeConfirmationComplete = true;
                    _isRoutePickUpPointConfirmationExpanded = true;
                    _isRouteTimeConfirmationExpanded = false;
                    _isCustomizingRouteTime = false; // Reset customization when moving to next step
                  });
                },
                selectedDaysPerWeek: _selectedDaysPerWeek,
                selectedRoute: _selectedRoute, // Pass the selected route
              )
                  : RouteTimeConfirmationContent( // Display Standard content
                onNext: () {
                  setState(() {
                    _isRouteTimeConfirmationComplete = true;
                    _isRoutePickUpPointConfirmationExpanded = true;
                    _isRouteTimeConfirmationExpanded = false;
                    _isCustomizingRouteTime = false; // Reset customization when moving to next step
                  });
                },
                pickUpAddress: _pickUpAddress,
                dropOffAddress: _dropOffAddress,
                onChangeDestination: _changeDaysDestination,
                onCustomize: (selectedRoute, pickUpAddress, selectedDays) { // Modified to receive selectedRoute
                  setState(() {
                    _isCustomizingRouteTime = true;
                    // Store the selected route from the standard view to pass to the customized view
                    _selectedRoute = selectedRoute; // Add this line
                  });
                },
                selectedDaysPerWeek: _selectedDaysPerWeek,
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
                pickUpLat: _pickUpLat ?? 0.0, // Use null-aware operator with default, or use ! if always guaranteed
                pickUpLng: _pickUpLng ?? 0.0,
                dropOffAddress: _dropOffAddress,
                dropOffLat: _dropOffLat ?? 0.0,
                dropOffLng: _dropOffLng ?? 0.0,
                pickUpTime: _pickUpTime,
                dropOffTime: _dropOffTime,
                selectedDaysOfWeek: _selectedDaysPerWeek, // Now List<String>
                packageId: _packageId ?? 0, // Pass the selected packageId here, provide a default if null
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
                  ? FutureBuilder<Subscription>(
                future: _subscriptionFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error loading subscription: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    return FinalConfirmationContentUniversityBus(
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



      bottomNavigationBar: _hideUIElements ? null : NavigationBottom( // Conditionally render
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
            padding: const EdgeInsets.only(left: 10.0),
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
                          : const Center( // Changed from `isExpanded ? null : ...`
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
              Icon( // This icon is now correctly placed within the Row's children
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
