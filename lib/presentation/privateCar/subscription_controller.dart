import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/privateCar/subscription_repo.dart';

import '../../domain/models/Private_car_subscription_model/private_car_subscription.dart';

final subscriptionStateProvider = StateNotifierProvider<
    SubscriptionController, AsyncValue<String>>((ref) {
  final repo = ref.watch(subscriptionRepositoryProvider);
  return SubscriptionController(repo);
});

class SubscriptionController extends StateNotifier<AsyncValue<String>> {
  final SubscriptionRepository _repo;

  SubscriptionController(this._repo) : super(const AsyncValue.data(""));

  Future<void> subscribe(PrivateCarSubscription sub) async {
    state = const AsyncValue.loading();
    try {
      final id = await _repo.createPrivateCarSubscription(sub);
      state = AsyncValue.data(id);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
