import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../live_tracking/map.dart';
import '../resources/color_manager.dart';




class SchoolBusTrackingSubscription extends StatelessWidget {
  const SchoolBusTrackingSubscription({super.key});



  @override
  Widget build(BuildContext context) {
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
              // Upcoming Pick-up Section
              Row(
                children: [
                  const Icon(Icons.bus_alert, color: Colors.blueAccent, size: 28),
                  const SizedBox(width: 8.0),
                  Text(
                    'Upcoming ',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueAccent,
                    ),
                  ),
                  Text(
                    'Pick-up',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.normal,
                      fontSize: 18.0,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '6:45 AM',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 18.0,
                      color: Colors.blueAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon( Icons.circle_outlined,
                        size: 10,
                        color: ColorManager.black,
                      ),
                      SizedBox(
                        height: 40,
                        child: CustomPaint(
                          painter: DashedLinePainter(),
                        ),
                      ),
                      Icon(
                        Icons.circle,
                        color: ColorManager.black,
                        size: 10,
                      ),
                    ],
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Location #1 Lorem ipsum dolor sit amet...',
                          style: GoogleFonts.poppins(fontSize: 15.0, color: Colors.black),
                        ),
                        const SizedBox(height: 24.0), // Adjust spacing
                        Text(
                          'Location #2 Lorem ipsum dolor sit amet...',
                          style: GoogleFonts.poppins(fontSize: 15.0, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),

              // Scheduled Ride Section
              Text(
                'Scheduled Ride',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16.0),
              const Row(
                children: [
                  Icon(Icons.circle_outlined, size: 10, color: Colors.black),
                  SizedBox(width: 10.0),
                  Text('Pick-up Time', style: TextStyle(fontSize: 15.0, color: Colors.black)),
                  Spacer(),
                  Text('6:45 AM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0, color: Colors.black)),
                ],
              ),
              const SizedBox(height: 10.0),
              const Row(
                children: [
                  Icon(Icons.circle, size: 10, color: Colors.black),
                  SizedBox(width: 10.0),
                  Text('Drop-Off Time', style: TextStyle(fontSize: 15.0, color: Colors.black)),
                  Spacer(),
                  Text('3:30 PM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0, color: Colors.black)),
                ],
              ),
              const SizedBox(height: 24.0),

              // Manage and Cancel Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Handle Manage button press
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                      ),
                      child: Text(
                        'Manage',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Handle Cancel button press
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: 16.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),
              const Divider(
                height: 23,
                thickness: 1,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 8.0),

              // Submit a Complaint Section
              Row(
                children: [
                  const Icon(Icons.description_outlined, color: Colors.black, size: 24),
                  const SizedBox(width: 16.0),
                  Text(
                    'Submit a Complaint',
                    style: GoogleFonts.poppins(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios, color: Colors.black, size: 16),
                ],
              ),
              const SizedBox(height: 20), // Added some bottom padding for content
            ],
          ),
        ),
      ),
    );
  }
}