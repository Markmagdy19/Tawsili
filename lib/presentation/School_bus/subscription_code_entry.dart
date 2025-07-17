import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/School_bus/school-bus-subscription-details-screen.dart';
import 'package:tawsilii/presentation/School_bus/suscription_code_notifier.dart';

import '../resources/color_manager.dart';


class SubscriptionCodeState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;

  SubscriptionCodeState({this.isLoading = false, this.isSuccess = false, this.error});

  SubscriptionCodeState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
  }) {
    return SubscriptionCodeState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
    );
  }
}

class SubscriptionCodeScreen extends ConsumerWidget {
  final _codeController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionCodeProvider);

    // Listen for state changes to navigate (This is an alternative approach for navigation)
    // ref.listen<SubscriptionCodeState>(
    //   subscriptionCodeProvider,
    //   (previous, current) {
    //     if (current.isSuccess) {
    //       // Navigate to home screen on success
    //       Navigator.of(context).pushReplacement(
    //         MaterialPageRoute(builder: (context) => HomeScreen()), // Replace with your Home Screen widget
    //       );
    //     }
    //   },
    // );


    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back button press
            Navigator.pop(context);
          },
        ),
        title: const Text(""), // Empty title as per design
        elevation: 0, // No shadow
        backgroundColor: Colors.transparent, // Transparent app bar
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center, // Align content to the start
          children: [
            RichText(
              text:TextSpan(
                children: [
                  TextSpan(text:'Welcome,',style:TextStyle(fontSize: 20,fontWeight: FontWeight.w600,color: ColorManager.black)),
                  TextSpan(text:' Hazem!',style:TextStyle(fontSize: 20,fontWeight: FontWeight.w300,color: ColorManager.black)),

                ],
              ),
            ),


            const SizedBox(height: 8),
            const Text(
              "To School Bus Tracking Service.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: Row(
                children: [
                  Image.asset('assets/images/png/Group 625814.png'),
                  // Icon(Icons.directions_bus, size: 40), // Bus icon
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Get full access to the tracking service",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          "Enter the subscription Code below.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,

                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 60,
              width: 345,
              child: Container(
                decoration: BoxDecoration(
                  color: ColorManager.BlueNotification, // Light grey background for the text field
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: "Enter Code",
                    border: InputBorder.none, // No border
                    contentPadding: EdgeInsets.symmetric(horizontal: 23, vertical: 15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
            SizedBox(
              width: 167,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(subscriptionCodeProvider.notifier).onSubmit(
                    _codeController.text,
                    context,
                    // *** ADD THE THIRD ARGUMENT HERE ***
                        () {
                      // This callback will be executed on successful verification
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => SchoolBusSubscriptionDetailsScreen()), // Replace with your Home Screen widget
                      );
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.blue, // Blue background for the button
                  foregroundColor: Colors.white, // White text color
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Rounded corners
                  ),
                ),
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Submit",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(state.error!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}