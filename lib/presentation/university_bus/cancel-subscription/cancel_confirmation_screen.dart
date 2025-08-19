import 'package:flutter/material.dart';

import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';

class UniBusCancellationSuccessScreen extends StatelessWidget {
  final String subscriptionId;
  final String subscriptionTitle;

  const UniBusCancellationSuccessScreen({
    super.key,
    required this.subscriptionId,
    required this.subscriptionTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[100],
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
                decoration: BoxDecoration(
                  color: ColorManager.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/images/png/cancel2.png',
                  width: 60,
                  height: 60,
                ),
              ),
              const SizedBox(height: 32.0),
              // Text messages
              Text(
                '$subscriptionTitle - ID $subscriptionId',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: ColorManager.darkGray,
                    fontWeight: FontWeight.w400,
                    fontSize: 18
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                'Monthly Subscription',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: ColorManager.darkGray,
                    fontWeight: FontWeight.w400,
                    fontSize: 18
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                'Cancelled Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: ColorManager.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 18
                ),
              ),
              const SizedBox(height: 80.0),
              // Back to Home Button
              SizedBox(
                width: 225, // Make button full width
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.HomeRoute);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:ColorManager.darkGray, // Dark grey button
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