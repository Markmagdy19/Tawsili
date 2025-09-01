// Subscription_school_bus.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tawsilii/presentation/School_bus/school-bus-subscription-details-screen-byId.dart';
import '../Home/Api_service.dart';
import '../Home/Home_screen.dart'; // Assuming you might need PickDropOption
import '../complaint/complaint.dart';
import '../resources/color_manager.dart';

class SchoolBusTrackingSubscription extends StatefulWidget {
  final Map<String, dynamic> subscription;

  const SchoolBusTrackingSubscription({super.key, required this.subscription});

  @override
  State<SchoolBusTrackingSubscription> createState() =>
      _SchoolBusTrackingSubscriptionState();
}

class _SchoolBusTrackingSubscriptionState
    extends State<SchoolBusTrackingSubscription> {
  final ApiService _apiService = ApiService();
  late Future<List<Map<String, dynamic>>> _upcomingRidesFuture;

  @override
  void initState() {
    super.initState();
    _upcomingRidesFuture = _apiService
        .fetchUpcomingRides(widget.subscription['id'].toString());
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



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'School Bus Tracking',
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 25,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),

      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _upcomingRidesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No upcoming rides found.'));
                }

                final upcomingRides = snapshot.data!;

                return ListView.separated(
                  padding: const EdgeInsets.all(20.0),
                  itemCount: upcomingRides.length,
                  itemBuilder: (context, index) {
                    final ride = upcomingRides[index];
                    // Each ride gets its own dedicated card widget.
                    return _RideCard(ride: ride);
                  },
                  separatorBuilder: (context, index) => const SizedBox(height: 20),
                );
              },
            ),
          ),
          _buildInfoRow(
            iconPath: 'assets/images/png/Shape.png',
            iconColor: ColorManager.black,
            darkGrayText: 'Subscription',
            blackText: 'Details & Receipt',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SchoolBusSubscriptionDetailsScreenByID(
                  schoolId: widget.subscription['id'].toString(),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: _buildComplaintSection(context),


          ),


        ],
      ),
    );
  }

  // NEW METHOD: The complaint section is now part of the main state widget.
  Widget _buildComplaintSection(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ComplaintSupportScreen()),
        );
      },
      child: Row(
        children: [
          Image.asset('assets/images/png/file-dislike.png'),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              'Submit a Complaint',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
        ],
      ),
    );
  }
}

// NEW WIDGET: A dedicated widget to display the details of a single ride.
// This makes the code cleaner and reusable.
class _RideCard extends StatelessWidget {
  final Map<String, dynamic> ride;
  final ApiService _apiService = ApiService();

  _RideCard({required this.ride});

  String _formatTime(String? timeString) {
    if (timeString == null) return 'N/A';
    try {
      final parsableString = timeString.replaceFirst(' ', 'T');
      final dateTime = DateTime.parse(parsableString);
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      debugPrint("Error parsing time: $e");
      return 'Invalid Time';
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat('EEEE, MMMM d').format(dateTime); // e.g., Monday, August 25
    } catch (e) {
      return 'Invalid Date';
    }
  }


  @override
  Widget build(BuildContext context) {
    // Extracting data for clarity
    final pickUpAddress = ride['pick_up']?['address'] ?? 'Unknown';
    final dropOffAddress = ride['drop_off']?['address'] ?? 'Unknown';
    final pickupTime = _formatTime(ride['pick_up_time']);
    final dropOffTime = _formatTime(ride['drop_off_time']);
    final rideDate = _formatDate(ride['ride_date']);
    final rideDirection = (ride['direction'] as String?)?.replaceAll('_', ' ').toUpperCase() ?? 'RIDE';


    return Container(
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text(
          //   rideDate,
          //   style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
          // ),
          const SizedBox(height: 8),
          _buildUpcomingPickupCard(pickupTime, rideDirection),
          const _CustomDivider(),
          _buildDestinationSection(pickUpAddress, dropOffAddress),
          const _CustomDivider(),
          _buildScheduledRideSection(pickupTime, dropOffTime),
          const _CustomDivider(),
          _buildActionButtons(context, ride['id'].toString()),
          const _CustomDivider(),
          // REMOVED: _buildComplaintSection(context), from here
          const SizedBox(height: 20,),
          const _CustomDivider(),
        ],
      ),
    );
  }


  Widget _buildUpcomingPickupCard(String pickupTime, String direction) {
    return Row(
      children: [
        Image.asset('assets/images/png/smallBus.png', width: 30, height: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Upcoming'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                ),
                TextSpan(
                  text: 'Pick_Up'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                    color: ColorManager.blue,
                  ),
                ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),

        ),
        Text(
          pickupTime,
          style: GoogleFonts.poppins(
            color: ColorManager.blue,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDestinationSection(String from, String to) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destination',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildLocationItem(from, isFirst: true),
        _buildLocationItem(to, isLast: true),
      ],
    );
  }

  Widget _buildLocationItem(String address, {bool isFirst = false, bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          height: 50,
          child: Column(
            children: [
              Icon(Icons.circle_outlined, color: ColorManager.black, size: 10),
              if (!isLast)
                Expanded(
                  child: CustomPaint(
                    painter: DashedLinePainter(),
                    child: const SizedBox(width: 2),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            address,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduledRideSection(String pickupTime, String dropoffTime) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scheduled Ride',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildScheduledTimeItem('Pick-Up Time', pickupTime),
        _buildScheduledTimeItem('Drop-Off Time', dropoffTime),
      ],
    );
  }

  Widget _buildScheduledTimeItem(String label, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            label.contains('Pick-Up') ? Icons.circle_outlined : Icons.circle,
            size: 10,
            color: Colors.black,
          ),
          const SizedBox(width: 10.0),
          Text(label, style: GoogleFonts.poppins(fontSize: 15.0)),
          const Spacer(),
          Text(time, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, String rideId) {
    return Center(
      child: SizedBox(
        width: 126,
        height: 50,
        child: OutlinedButton(
          onPressed: () => _showCancelRideBottomSheet(context, rideId),
          style: OutlinedButton.styleFrom(
            backgroundColor: ColorManager.black,
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.black26),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text('Cancel', style: GoogleFonts.poppins()),
        ),
      ),
    );
  }

  void _showCancelRideBottomSheet(BuildContext context, String rideId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _CancelRideSheet(
          onConfirm: () {
            Navigator.pop(context); // Close the first sheet
            _showCancelRideConfirmationSheet(context, rideId);
          },
        );
      },
    );
  }
















  void _showCancelRideConfirmationSheet(BuildContext context, String rideId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _CancelRideConfirmationSheet(
          onDone: () async {
            try {
              await _apiService.cancelSchoolBusRide(rideId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('School bus ride cancelled successfully!')),
              );
              // Optionally, you might want to refresh the list of rides here.
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to cancel ride: $e')),
              );
            }
            Navigator.pop(context); // Close the confirmation sheet
          },
        );
      },
    );
  }
}



class _CancelRideSheet extends StatelessWidget {
  final VoidCallback onConfirm;
  const _CancelRideSheet({required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4, minChildSize: 0.2, maxChildSize: 0.6, expand: false,
      builder: (_, scrollController) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
        ),
        child: Column(
          children: [
            // Handle
            Container(width: 60, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(5))),
            const Spacer(),
            Image.asset('assets/images/png/cancel.png', width: 35, height: 24),
            const SizedBox(height: 10),
            const Text('Are you sure you wish to cancel your\nchild\'s upcoming pick-up?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.red), textAlign: TextAlign.center),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black87, foregroundColor: Colors.white, minimumSize: const Size(120, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: const Text('Yes, Cancel', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 20),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.black), foregroundColor: Colors.black, minimumSize: const Size(120, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: const Text('No', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}


class _CancelRideConfirmationSheet extends StatelessWidget {
  final VoidCallback onDone;

  const _CancelRideConfirmationSheet({required this.onDone});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4, minChildSize: 0.2, maxChildSize: 0.6, expand: false,
      builder: (_, scrollController) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/png/cancel.png', width: 35, height: 24),
            const SizedBox(height: 10),
            const Text('Child\'s Upcoming Pick-up is now\nCancelled!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.red), textAlign: TextAlign.center),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black87, foregroundColor: Colors.white, minimumSize: const Size(132, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Done', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}


class _CustomDivider extends StatelessWidget {
  const _CustomDivider();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0),
      child: Divider(height: 1, thickness: 1, color: ColorManager.divider),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1;
    double dashHeight = 4, dashSpace = 2, startY = 0;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}