import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../cancel-subscription/cancel subscription_screen.dart';
import 'api_service.dart';
import 'uni-bus-subscription-details.dart';

class ActiveUniversityBusSubscription extends StatefulWidget {
  final String subscriptionTitle;
  final String subscriptionId;
  final String subscriptionCode;

  const ActiveUniversityBusSubscription({
    super.key,
    required this.subscriptionTitle,
    required this.subscriptionId,
    required this.subscriptionCode,
  });

  @override
  State<ActiveUniversityBusSubscription> createState() =>
      _ActiveUniversityBusSubscriptionState();
}

class _ActiveUniversityBusSubscriptionState
    extends State<ActiveUniversityBusSubscription> {
  List<Map<String, dynamic>> _upcomingRides = [];
  bool _isLoading = true;
  List<String> _availableTimes = [];
  bool _isFetchingTimes = false;
  DateTime? _selectedTime;
  bool _showRescheduleSuccessMessage = false;

  late ApiServicesUniBus _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = ApiServicesUniBus();
    _fetchUpcomingRides();
  }

  Future<void> _fetchUpcomingRides() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final rides = await _apiService.fetchUpcomingRides(widget.subscriptionId);
      if (mounted) {
        setState(() {
          _upcomingRides = rides;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _upcomingRides = [];
        });
      }
      debugPrint('Error fetching upcoming rides: $e');
    }
  }

  Future<void> _fetchTimesForReschedule(String routeId) async {
    setState(() {
      _isFetchingTimes = true;
      _availableTimes = [];
      _selectedTime = null;
    });

    final String currentDay =
    DateFormat('EEEE').format(DateTime.now()).toLowerCase();
    try {
      final times = await _apiService.fetchAvailableTimes(routeId, currentDay);
      if (mounted) {
        setState(() {
          _availableTimes = times;
          _isFetchingTimes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFetchingTimes = false;
        });
      }
      debugPrint('Error fetching available times: $e');
    }
  }

  Future<void> _handleRescheduleRequest(String rideId) async {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a time to reschedule.'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    final formattedTime = DateFormat('HH:mm:ss').format(_selectedTime!);

    try {
      await _apiService.rescheduleRide(rideId, formattedTime);
      await _fetchUpcomingRides();

      if (mounted) {
        setState(() {
          _showRescheduleSuccessMessage = true;
        });
        Future.delayed(
          const Duration(seconds: 3),
              () {
            if (mounted) {
              setState(() {
                _showRescheduleSuccessMessage = false;
              });
            }
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to reschedule ride: $e'),
              backgroundColor: Colors.red),
        );
      }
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
                          'University Bus Service',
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
        padding: const EdgeInsets.only(left: 16.0, top: 45, right: 20),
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
                  builder: (context) => UniBusSubscriptionDetailsScreen(
                    subscriptionId: widget.subscriptionId,
                  ),
                ),
              ),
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
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _upcomingRides.isNotEmpty
                ? Column(
              children: _upcomingRides
                  .map((ride) => _buildUpcomingRideWidget(ride))
                  .toList(),
            )
                : const SizedBox.shrink(),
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
                        builder: (context) => UniBusCancellationScreen(
                          subscriptionId: widget.subscriptionId,
                          subscriptionTitle: '${widget.subscriptionTitle} ',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(283, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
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

  Widget _buildUpcomingRideWidget(Map<String, dynamic> ride) {
    final String rideId = ride['id'].toString();
    final String scheduledTimeString = ride['scheduled_time'] as String? ?? '';
    String formattedTime = 'N/A';

    if (scheduledTimeString.isNotEmpty) {
      try {
        final parsedTime = DateTime.parse(scheduledTimeString);
        formattedTime = DateFormat('hh:mm a').format(parsedTime);
      } catch (e) {
        debugPrint("Error parsing date: $e");
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: Row(
            children: [
              Image.asset(
                'assets/images/png/bus.png',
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
                        text: 'Your Upcoming ',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue,
                        ),
                      ),
                      TextSpan(
                        text: 'Ride',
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
                formattedTime,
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
          leading: const Icon(Icons.access_time, color: Colors.black),
          title: const Text('Reschedule Your Upcoming Ride'),
          onExpansionChanged: (isExpanded) {
            if (isExpanded) {
              final routeId = ride['route_id']?.toString();
              if (routeId != null) {
                _fetchTimesForReschedule(routeId);
              } else {
                debugPrint("route_id not found for this ride");
              }
            } else {
              setState(() {
                _availableTimes = [];
                _selectedTime = null;
                _showRescheduleSuccessMessage = false;
              });
            }
          },
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  if (_isFetchingTimes)
                    const Center(child: CircularProgressIndicator())
                  else if (_availableTimes.isNotEmpty)
                    Wrap(
                      spacing: 10.0,
                      runSpacing: 10.0,
                      children: _availableTimes.map((timeString) {
                        final time = DateTime.parse(timeString);
                        final isSelected = _selectedTime == time;
                        return SizedBox(
                          width: 100,
                          height: 40,
                          child: ChoiceChip(
                            label: Text(DateFormat('hh:mm a').format(time)),
                            selected: isSelected,
                            selectedColor: ColorManager.blue,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : ColorManager.blue,
                              fontWeight: FontWeight.bold,
                            ),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: ColorManager.blue,
                              width: 1,
                            ),
                            onSelected: (bool selected) {
                              setState(() {
                                _selectedTime = selected ? time : null;
                              });
                            },
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    )
                  else
                    const Center(
                      child: Text('No available times for rescheduling.'),
                    ),
                  const SizedBox(height: 30),
                  Center(
                    child: ElevatedButton(
                      onPressed: _selectedTime == null
                          ? null
                          : () => _handleRescheduleRequest(rideId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.darkGray,
                        foregroundColor: Colors.white,
                        minimumSize: Size(
                          MediaQuery.of(context).size.width * 0.9,
                          60,
                        ),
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
                  if (_showRescheduleSuccessMessage)
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Column(
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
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
        const SizedBox(height: 16),
        ExpansionTile(
          leading: const Icon(Icons.remove_circle_outline, color: Colors.black),
          title: const Text('Cancel Your Upcoming Ride'),
          children: [
            const SizedBox(height: 10),
            Image.asset('assets/images/png/cancel.png', width: 35, height: 24),
            const SizedBox(height: 10),
            const Text(
              'Are you sure you wish to cancel your\nUpcoming Ride?',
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
                  onPressed: () async {
                    try {
                      final bool success =
                      await _apiService.cancelUniBusUpcomingRide(rideId);
                      if (mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Your upcoming ride has been successfully canceled.'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _fetchUpcomingRides();
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to cancel ride: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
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
            const SizedBox(height: 20),
          ],
        ),
      ],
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
              const Icon(Icons.arrow_forward_ios,
                  size: 16.0, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}
