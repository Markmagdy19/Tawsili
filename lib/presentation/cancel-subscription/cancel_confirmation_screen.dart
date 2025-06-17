import 'package:flutter/material.dart';

class CancellationSuccessScreen extends StatelessWidget {
  const CancellationSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEE6E7), // Light pink background
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Make app bar transparent
        elevation: 0, // Remove shadow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // Handle back button press
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // Red checkmark icon
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: const BoxDecoration(
                  color: Color(0xFFE44A4A),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/images/png/cancel2.png',
                  width: 60,
                  height: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32.0),
              // Text messages
              Text(
                'Package# 1- ID 12NJ01SR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                'Monthly Subscription',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                'Cancelled Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 40.0),
              // Back to Home Button
              SizedBox(
                width: double.infinity, // Make button full width
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Handle "Back to Home"
                    // Typically, you'd navigate back to the home screen
                    // For example: Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => HomeScreen()), (route) => false);
                    Navigator.pop(context); // Goes back to the previous screen for simplicity
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF333333), // Dark grey button
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0), // Rounded corners
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back, color: Colors.white), // Back arrow icon
                  label: const Text(
                    'Back to Home',
                    style: TextStyle(
                      fontSize: 18.0,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}