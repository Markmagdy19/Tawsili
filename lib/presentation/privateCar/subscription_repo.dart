import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/Private_car_subscription_model/private_car_subscription.dart';



final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  dio.options.headers = {
    'Authorization': 'Bearer your_token',
    'Content-Type': 'application/json',
  };
  return dio;
});
final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return SubscriptionRepository(dio);
});

class SubscriptionRepository {
  final Dio _dio;

  SubscriptionRepository(this._dio);

  Future<String> createPrivateCarSubscription(PrivateCarSubscription sub) async {
    final response = await _dio.post(
      '/api/subscriptions/private-car',
      data: sub.toJson(),
    );

    if (response.statusCode == 200 && response.data['status'] == 'success') {
      return response.data['subscription_id'];
    } else {
      throw Exception('Failed to create subscription');
    }
  }
}
