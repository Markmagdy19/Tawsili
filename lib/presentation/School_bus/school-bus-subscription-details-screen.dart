import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import flutter_riverpod
import 'package:google_fonts/google_fonts.dart';
import 'package:tawsilii/presentation/Home/Home_screen.dart';
import '../../domain/models/route_point/route_point.dart';
import '../resources/color_manager.dart';
import 'package:tawsilii/presentation/School_bus/suscription_code_notifier.dart'; // Import your notifier





class SchoolBusSubscriptionDetailsScreen extends ConsumerWidget {
  const SchoolBusSubscriptionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionState = ref.watch(subscriptionCodeProvider);
    final subscriptionDetails = subscriptionState.subscriptionDetails;

    if (subscriptionState.isLoading) {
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
            // Ensure subscriptionState.error is also handled, as it can be null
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
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );          },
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
                  Image.asset('assets/images/png/Shape.png',width:25.6 ,height: 33,color: ColorManager.black,)    ,                    const SizedBox(width: 8),

                  const SizedBox(width: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Subscription',
                        style: TextStyle(
                          color: ColorManager.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Details',
                        style: TextStyle(
                          color: ColorManager.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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

              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    // Safely access profilePicture, provide default if null or empty
                    backgroundImage: (subscriptionDetails.child?.profilePicture?.isNotEmpty ?? false)
                        ? NetworkImage(subscriptionDetails.child!.profilePicture!) as ImageProvider<Object>
                        : const AssetImage('assets/images/png/profile_pic.png'), // Placeholder asset
                  ),
                  const SizedBox(width: 16.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        subscriptionDetails.child?.name ?? 'Mark Magdy', // Dynamic child name
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0,
                          color: ColorManager.darkGray,
                        ),
                      ),
                      Text(
                        subscriptionDetails.child?.schoolName ?? 'مدرسة الاختبار ', // Dynamic school name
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
                  // Safely access code
                  Text(
                    subscriptionDetails.code??'', // Code is required, so no `?` or `!` needed after `code`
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
              // Dynamically generate route points - ensure routePoints list itself is not null
              // Use .map((point) => ...) if you are certain routePoints is not null due to previous null check.
              // If routePoints could be null, use `subscriptionDetails.routePoints?.asMap().entries.map(...)`
              ...(subscriptionDetails.routePoints ?? []).asMap().entries.map((entry) {
                int index = entry.key;
                RoutePoint point = entry.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: index == (subscriptionDetails.routePoints?.length ?? 0) - 1 ? 0 : 24.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          SizedBox(height: 5),
                          Icon(
                            index == (subscriptionDetails.routePoints?.length ?? 0) - 1
                                ? Icons.circle
                                : Icons.circle_outlined,
                            size: 10,
                            color: ColorManager.black,
                          ),
                          if (index < (subscriptionDetails.routePoints?.length ?? 0) - 1)
                            SizedBox(
                              height: 50,
                              child: CustomPaint(
                                painter: DashedLinePainter(),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Text(
                          point.address ?? 'N/A', // Dynamic address, provide default if null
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
                      _formatTime(subscriptionDetails.time?.isNotEmpty == true ? subscriptionDetails.time![0].time : ''),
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
                      _formatTime(subscriptionDetails.time != null && subscriptionDetails.time!.length > 1 ? subscriptionDetails.time![1].time : ''),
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
                  // Safely access bus picture
                  (subscriptionDetails.bus?.picture?.isNotEmpty ?? false)
                      ? Image.network(
                    subscriptionDetails.bus!.picture!,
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
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Safely access plateLetter and plateNumber
                        Text(
                          '${subscriptionDetails.bus?.plateLetter ?? 'ق ب ع'}   ${subscriptionDetails.bus?.plateNumber ?? '2847'}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.black,
                          ),
                          // Removed textDirection: TextDirection.rtl,
                        ),
                        // Safely access color, make, and model
                        SizedBox(height: 4,),
                        Text(
                          '${subscriptionDetails.bus?.color ?? ''} ${subscriptionDetails.bus?.make ?? ''} ${subscriptionDetails.bus?.model ?? ''}',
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
    // Add this check to handle empty or null strings gracefully
    if (dateTimeString.isEmpty) {
      return 'N/A'; // Or some other default text
    }
    try {
      final DateTime dateTime = DateTime.parse(dateTimeString.replaceFirst(' ', 'T'));
      int hour = dateTime.hour;
      final String ampm = hour >= 12 ? 'PM' : 'AM';
      hour = hour % 12;
      if (hour == 0) {
        hour = 12; // 12 AM or 12 PM
      }
      final String minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute $ampm';
    } catch (e) {
      print('Error parsing date/time: $e');
      return dateTimeString; // Return original string if parsing fails
    }
  }





}


class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 1;
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;
    while (startY < size.height+3) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}