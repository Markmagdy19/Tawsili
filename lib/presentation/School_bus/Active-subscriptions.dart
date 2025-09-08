import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/School_bus/suscription_code_notifier.dart';

import 'Subscription_school_bus.dart';

final allSubscriptionsProvider = FutureProvider.autoDispose((ref) async {
  final notifier = ref.watch(subscriptionCodeProvider.notifier);
  return notifier.fetchAllSchoolSubscriptions();
});

class SchoolBusTrackingScreen extends ConsumerWidget {
  const SchoolBusTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsyncValue = ref.watch(allSubscriptionsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
        title:  Text(
          'School_Bus_Tracking'.tr(),
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFEEF6FF),
              Color(0xFF96BEF1),
            ],
            stops: [0.0, 0.5481, 1.0],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: subscriptionsAsyncValue.when(

            loading: () => const Center(child: CircularProgressIndicator()),

            error: (error, stack) => Center(child: Text('Error: $error')),

            data: (data) {
              final List<dynamic> subscriptionsData = data['data']['subscriptions'];

              if (subscriptionsData.isEmpty) {
                return  Center(
                    child: Text("No_active_subscriptions_found".tr()));
              }

              return ListView.builder(
                itemCount: subscriptionsData.length,
                itemBuilder: (context, index) {
                  final subscription = subscriptionsData[index];
                  // Build a card for each subscription
                  return _buildChildInfoCard(context, subscription);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChildInfoCard(BuildContext context, Map<String, dynamic> subscription) {
    final childFullName = subscription['child']['name'] ?? 'N/A';
    final subscriptionId = subscription['code'] ?? 'N/A';
    final List<dynamic> upcomingRides = subscription['rides'] ?? [];

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SchoolBusTrackingSubscription(subscription: subscription,),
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    childFullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                   Text(
                    "Subscription_ID_Number".tr(),
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subscriptionId,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontWeight: FontWeight.w300,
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