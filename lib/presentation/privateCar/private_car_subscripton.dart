import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/privateCar/subscription_controller.dart';

import '../../domain/models/Private_car_subscription_model/private_car_subscription.dart';

class PrivateCarSubscriptionForm extends ConsumerWidget {
  final pickupController = TextEditingController();
  final dropoffController = TextEditingController();
  final timeSlotController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Private Car Subscription')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: pickupController, decoration: InputDecoration(labelText: 'Pickup Location')),
            TextField(controller: dropoffController, decoration: InputDecoration(labelText: 'Drop-off Location')),
            TextField(controller: timeSlotController, decoration: InputDecoration(labelText: 'Time Slot')),
            const SizedBox(height: 20),
            state.when(
              data: (subId) => ElevatedButton(
                onPressed: () {
                  final sub = PrivateCarSubscription(
                    pickupLocation: pickupController.text,
                    dropoffLocation: dropoffController.text,
                    timeSlot: timeSlotController.text,
                  );
                  ref.read(subscriptionStateProvider.notifier).subscribe(sub);
                },
                child: Text('Subscribe'),
              ),
              loading: () => CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
