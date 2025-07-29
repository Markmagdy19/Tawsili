import 'package:flutter/material.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import '../Subscription_private_car_package/api-service-time.dart';
import 'cancel_confirmation_screen.dart';

class CancellationScreen extends StatelessWidget {
  final String subscriptionId;
  final String subscriptionTitle;
  final ApiServices apiService = ApiServices();

   CancellationScreen({
    super.key,
    required this.subscriptionId,
    required this.subscriptionTitle,
  });

  Future<void> _handleCancellation(BuildContext context) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Call the API to cancel subscription
      final success = await apiService.cancelSubscription(subscriptionId);

      // Dismiss loading indicator
      Navigator.of(context).pop();

      if (success) {
        // Navigate to success screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CancellationSuccessScreen(
              subscriptionId: 'subscriptionId',
              subscriptionTitle: 'subscriptionTitle',
            ),
          ),
        );




        // Navigator.push(
        //   context,
        //   Routes.CancelRoute2,
        //   arguments: {
        //     'subscriptionId': subscriptionId,
        //     'subscriptionTitle': subscriptionTitle,
        //   },
        // );
      }
    } catch (e) {
      // Dismiss loading indicator
      Navigator.of(context).pop();

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cancel subscription: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Red 'X' image
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration:  BoxDecoration(
                  color: ColorManager.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/images/png/cancel1.png', // Replace with your image path
                  width: 60,
                  height: 60,
                  // color: Colors.red,
                ),
              ),
              const SizedBox(height: 32.0),

              // Text message
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  children:  [
                    TextSpan(
                      text: 'Are you sure you wish to cancel your monthly subscription plan,\n',
                      style: TextStyle(
                          color: ColorManager.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18
                      ),
                    ),
                    TextSpan(
                      text: '$subscriptionTitle - ID $subscriptionId ?',
                      style: TextStyle(
                          color: ColorManager.darkGray,
                          fontWeight: FontWeight.w400,
                          fontSize: 18
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40.0),

              // Buttons
              Row(
                children: [
                  Expanded( // Use Expanded to make the button take available space
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        side: const BorderSide(color:ColorManager.darkGray,),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      child: const Text(
                        'No, Go Back',
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w600,
                          color: ColorManager.darkGray,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0), // Use width for horizontal spacing

                  // Yes, Cancel Button
                  Expanded( // Use Expanded to make the button take available space
                    child:   ElevatedButton(
                      onPressed: () => _handleCancellation(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.red,
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      child: const Text(
                        'Yes, Cancel',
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
            ],
          ),
        ),
      ),
    );
  }
}