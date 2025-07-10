import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/School_bus/school-bus-subscription-details-screen.dart';

import '../resources/color_manager.dart';


class SchoolBusTrackingScreen extends StatelessWidget {
  const SchoolBusTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
        title: const Text(
          'School Bus Tracking',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, // Corresponds to 180deg (from top to bottom)
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF), // #FFFFFF at 0%
              Color(0xFFEEF6FF), // #EEF6FF at 54.81%
              Color(0xFF96BEF1), // #96BEF1 at 100%
            ],
            stops: [0.0, 0.5481, 1.0], // Corresponding stop values
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              SizedBox(height: 15,),
              _buildChildInfoCard(context), // Pass context to the helper method
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChildInfoCard(BuildContext context) { // Accept BuildContext
    return InkWell( // Wrap with InkWell
      onTap: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const SchoolBusSubscriptionDetailsScreen(),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage('assets/images/png/smallBoy.png'),
              backgroundColor: Colors.transparent,
            ),
            const SizedBox(width: 16.0),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Child's Full Name",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.0),
                  Text(
                    "Subscription ID Number",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "T2KHJ69U",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}