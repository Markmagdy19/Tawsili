import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../chat/chat_driver/chat_driver_screen.dart';
import '../../live_tracking/live_tracking_page-priv-car.dart';
import '../../resources/color_manager.dart'; // For making phone calls

class PrivRideDetailsScreen extends StatelessWidget {
  const PrivRideDetailsScreen({super.key});

  final String _driverPhoneNumber = '01207169677'; // Driver's phone number from live_tracking_page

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
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Ride Details',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 25,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Private Car Service / Package #1
            Padding(
              padding: const EdgeInsets.only(left:55.0),
              child: const Text(
                'Private Car Service / Package# 1',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Your Ride will arrive in 4 mins
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Your Ride ',
                    style: TextStyle(
                      fontSize: 18,
                      color: ColorManager.blue,
                      fontWeight: FontWeight.w400,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'will arrive in',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '4 mins',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),

            const SizedBox(height: 24),

            // Driver & Car details
            const Text(
              'Driver & Car details',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              // padding: const EdgeInsets.all(16.0),
              // decoration: BoxDecoration(
              //   color: Colors.white,
              //   borderRadius: BorderRadius.circular(10),
              //   boxShadow: [
              //     BoxShadow(
              //       color: Colors.grey.withOpacity(0.2),
              //       spreadRadius: 1,
              //       blurRadius: 5,
              //       offset: const Offset(0, 3),
              //     ),
              //   ],
              // ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Driver Image
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ColorManager.blue,
                            width: 3.0,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 30,
                          backgroundImage: AssetImage(
                              'assets/images/png/driver_avatar.png'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Driver Name and Rating
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mohamed Rezk',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ColorManager.black,
                            ),
                          ),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < 4
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 18,
                              );
                            }),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Chat and Call icons
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Image.asset(
                            'assets/images/png/chat.png',
                            width: 42,
                            height: 42,
                            color: ColorManager.blue,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ChatDriverScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: ColorManager.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Image.asset(
                            'assets/images/png/dial.png',
                            width: 42,
                            height: 42,
                          ),
                          onPressed: () async {
                            final Uri launchUri = Uri(
                              scheme: 'tel',
                              path: _driverPhoneNumber,
                            );
                            if (await canLaunchUrl(launchUri)) {
                              await launchUrl(launchUri);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                  Text('Could not launch phone dialer.'),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Car Image
                      Image.asset(
                        'assets/images/png/car_model.png',
                        width: 121,
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 10),
                      // Car Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'ق ب ع 2847',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: ColorManager.black,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            Text(
                              'Silver BYD SUV',
                              style: TextStyle(
                                fontSize: 14,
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
                ],
              ),
            ),
            const SizedBox(height: 24),

            Center(
              child: Container( // Added a Container to give the Stack a defined height and width
                height: 105, // Height from the image provided
                width: 349, // Width from the image provided
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/png/map-screenshot.png', // Replace with your actual background map image
                        fit: BoxFit.cover,
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const LiveTrackingPage()),
                          );
                        },
                        child: SizedBox(
                          width: 300,
                          height: 61,
                          child: Container(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            decoration: BoxDecoration(
                              color: Colors.white, // The white background for the text and icon
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 1,
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min, // To make the row shrink to its content
                              children: [
                                Image.asset('assets/images/png/map-pin.png',width: 19,height: 21,color: ColorManager.black,),
                                
                                // Icon(Icons.location_on, color: ColorManager.blue),
                                const SizedBox(width: 8),
                                Text(
                                  'Track Vehicle on map',
                                  style: TextStyle(
                                    color: ColorManager.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 8), // Added some spacing before the arrow
                                Icon(Icons.arrow_forward_ios,
                                    color: ColorManager.blue, size: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),



            const SizedBox(height: 7),

            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),


            const SizedBox(height: 24),

            // Destination
            const Text(
              'Destination',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),

            // Pick-Up Location
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 5),
                    Icon(
                      Icons.circle_outlined,
                      color: ColorManager.blue,
                      size: 10,
                    ),
                    SizedBox(
                      height: 40,
                      child: CustomPaint(
                        painter: DashedLinePainter(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pick-Up Location',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.black,
                        ),
                      ),
                      const SizedBox(height: 25), // Adjusted for spacing
                    ],
                  ),
                ),
              ],
            ),

            // Drop-off Location
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Icon(
                      Icons.circle,
                      color: ColorManager.blue,
                      size: 10,
                    ),
                  ],
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    'Drop_off Location',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ColorManager.black,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Re-using DashedLinePainter and ColorManager from live_tracking_page-priv-car.dart
class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.5;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
