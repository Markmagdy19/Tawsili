import 'package:json_annotation/json_annotation.dart';

part 'private_car_subscription.g.dart';

@JsonSerializable()
class PrivateCarSubscription {
  final String pickupLocation;
  final String dropoffLocation;
  final String timeSlot;

  PrivateCarSubscription({
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.timeSlot,
  });

  factory PrivateCarSubscription.fromJson(Map<String, dynamic> json) =>
      _$PrivateCarSubscriptionFromJson(json);
  Map<String, dynamic> toJson() => _$PrivateCarSubscriptionToJson(this);
}
