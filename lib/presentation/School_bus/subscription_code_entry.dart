import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/School_bus/school-bus-subscription-details-screen.dart';
import 'package:tawsilii/presentation/School_bus/suscription_code_notifier.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

import '../Authentication/Login/auth_service-login.dart';
import '../profile_setup/profile_setup/profile_Notifier.dart';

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

    final userProfileAsyncValue = ref.watch(userProfileProvider); //




    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(""),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RichText(
              text:TextSpan(
                children: [
                  TextSpan(text:'Welcome'.tr(),style:TextStyle(fontSize: 20,fontWeight: FontWeight.w600,color: ColorManager.black)),
                  // Display user name from API here
                  userProfileAsyncValue.when( //
                    data: (user) => TextSpan( //
                      text: user.first_name ?? 'Mark Magdy', //
                      style: TextStyle( //
                        fontSize: 20, // Adjusted font size to match "Welcome,"
                        fontWeight: FontWeight.w300, // Adjusted font weight
                        color: ColorManager.black, //
                      ),
                    ),
                    loading: () =>  TextSpan( //
                      text: 'Loading...', //
                      style: TextStyle( //
                        fontSize: 20, // Adjusted font size
                        fontWeight: FontWeight.w300, // Adjusted font weight
                        color: ColorManager.black, //
                      ),
                    ),
                    error: (err, stack) =>  TextSpan( //
                      text: 'User Name', //
                      style: TextStyle( //
                        fontSize: 20, // Adjusted font size
                        fontWeight: FontWeight.w300, // Adjusted font weight
                        color: ColorManager.black, //
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
             Text(
              "To_School_Bus_Tracking_Service".tr(),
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
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Get_full_access_to_the_tracking_service".tr(),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          "Enter_the_subscription_Code_below".tr(),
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
                  color: ColorManager.BlueNotification,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _codeController,
                  decoration:  InputDecoration(
                    labelText: "Enter_Code".tr(),
                    border: InputBorder.none,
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
                        () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => SchoolBusSubscriptionDetailsScreen()),
                      );
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    :  Text(
                  "Submit".tr(),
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