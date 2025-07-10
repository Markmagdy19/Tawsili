import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import flutter_riverpod
import 'package:google_fonts/google_fonts.dart';
import '../../domain/models/route_point/route_point.dart';
import '../live_tracking/map.dart';
import '../resources/color_manager.dart';
import 'package:tawsilii/presentation/School_bus/suscription_code_notifier.dart'; // Import your notifier




class SchoolBusSubscriptionDetailsScreen extends ConsumerWidget { // Change to ConsumerWidget
  const SchoolBusSubscriptionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionState = ref.watch(subscriptionCodeProvider); // Watch the provider
    final subscriptionDetails = subscriptionState.subscriptionDetails; // Get the details

    if (subscriptionState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text('School Bus Tracking', style: GoogleFonts.poppins(color: Colors.black)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (subscriptionDetails == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text('School Bus Tracking', style: GoogleFonts.poppins(color: Colors.black)),
        ),
        body: Center(
          child: Text(
            subscriptionState.error ?? 'No subscription details available. Please enter a valid code.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // No shadow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'School Bus Tracking',
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 25,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  Image.asset('assets/images/png/Shape.png',width:25.6 ,height: 33,color: Colors.black)    ,                    const SizedBox(width: 8),
                  const SizedBox(width: 8.0),
                  Text(
                    'Subscription',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    'Details',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14.0),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),

              // Child's Full Name Section
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: subscriptionDetails.child.profilePicture!.isNotEmpty
                        ? NetworkImage(subscriptionDetails.child.profilePicture!
                    ) as ImageProvider<Object>?
                        : const AssetImage('assets/images/png/profile_pic.png'), // Placeholder
                  ),
                  const SizedBox(width: 16.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscriptionDetails.child.name, // Dynamic child name
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0,
                          color: ColorManager.darkGray,
                        ),
                      ),
                      Text(
                        subscriptionDetails.child.schoolName, // Dynamic school name
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: 14.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),

              const SizedBox(height: 10.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Subscription Plan ID',
                    style: TextStyle(fontSize: 16.0, color: Colors.black,fontWeight: FontWeight.bold,),
                  ),
                  Text(
                    subscriptionDetails.code, // Dynamic subscription code
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),

              // Destination Section
              Text(
                'Destination',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16.0),
              // Dynamically generate route points
              ...subscriptionDetails.routePoints.asMap().entries.map((entry) {
                int index = entry.key;
                RoutePoint point = entry.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: index == subscriptionDetails.routePoints.length - 1 ? 0 : 24.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Icon(
                            index == subscriptionDetails.routePoints.length - 1
                                ? Icons.circle // Last point is a filled circle
                                : Icons.circle_outlined, // Other points are outlined
                            size: 10,
                            color: ColorManager.black,
                          ),
                          if (index < subscriptionDetails.routePoints.length - 1)
                            SizedBox(
                              height: 40, // Height for the dashed line between points
                              child: CustomPaint(
                                painter: DashedLinePainter(),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Text(
                          point.address, // Dynamic address
                          style: GoogleFonts.poppins(fontSize: 15.0, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 10.0),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              // Scheduled Bus Time Section
              Text(
                'Scheduled Bus Time',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  const Icon(Icons.circle_outlined, size: 10, color: Colors.black),
                  const SizedBox(width: 10.0),
                  const Text('Pick-up Time', style: TextStyle(fontSize: 15.0, color: Colors.black)),
                  const Spacer(),
                  Text(
                    // Format departureTime as needed, e.g., "HH:MM AM/PM"
                      _formatTime(subscriptionDetails.departureTime), // Dynamic departure time
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0, color: Colors.black)),
                ],
              ),
              const SizedBox(height: 10.0),
              Row(
                children: [
                  const Icon(Icons.circle, size: 10, color: Colors.black),
                  const SizedBox(width: 10.0),
                  const Text('Drop-Off Time', style: TextStyle(fontSize: 15.0, color: Colors.black)),
                  const Spacer(),
                  Text(
                    // Format returnTime as needed
                      _formatTime(subscriptionDetails.returnTime), // Dynamic return time
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0, color: Colors.black)),
                ],
              ),
              const SizedBox(height: 24.0),

              // Bus Details Section
              Text(
                'Bus Details',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  subscriptionDetails.bus.picture!.isNotEmpty
                      ? Image.network(
                    subscriptionDetails.bus.picture!,
                    width: 120,
                    height: 80,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/png/BusKeber.png', // Fallback to local asset
                      width: 120,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                  )
                      : Image.asset(
                    'assets/images/png/BusKeber.png', // Default local asset
                    width: 120,
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 16.0), // Reduced width to give more space for text
                  Expanded( // Use Expanded to ensure text doesn't overflow
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${subscriptionDetails.bus.plateLetter} ${subscriptionDetails.bus.plateNumber}', // Dynamic plate info
                          style:  TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.black,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        Text(
                          '${subscriptionDetails.bus.color} ${subscriptionDetails.bus.make} ${subscriptionDetails.bus.model}', // Dynamic car make and model
                          style: TextStyle(
                            fontSize: 13,
                            color: ColorManager.darkGray,
                            fontWeight: FontWeight.w300,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String dateTimeString) {
    try {
      final DateTime dateTime = DateTime.parse(dateTimeString);
      int hour = dateTime.hour;
      final String ampm = hour >= 12 ? 'PM' : 'AM';
      hour = hour % 12;
      if (hour == 0) {
        hour = 12; // 12 AM or 12 PM
      }
      final String minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute $ampm';
    } catch (e) {
      print('Error parsing date/time: $e'); // Log the error for debugging
      return dateTimeString; // Return original if parsing fails
    }
  }
}