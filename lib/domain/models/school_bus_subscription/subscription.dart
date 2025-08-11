// subscription.dart

import 'package:json_annotation/json_annotation.dart';
import '../Bus/Bus.dart';
import '../child/child.dart';
import '../route_point/route_point.dart';
part 'subscription.g.dart';

// 👇 STEP 1: ADD THIS HELPER FUNCTION
Bus? _busFromJson(dynamic json) {
  if (json is Map<String, dynamic>) {
    return Bus.fromJson(json);
  }
  return null;
}


@JsonSerializable()
class Subscription {
  final int id;
  final String? code;
  @JsonKey(name: 'subscription_date')
  final String? subscriptionDate;
  final Child? child;
  @JsonKey(name: 'route_points')
  final List<RoutePoint>? routePoints;
  @JsonKey(name: 'departure_time')
  final String? departureTime;
  @JsonKey(name: 'return_time')
  final String? returnTime;

  // 👇 STEP 2: ADD THIS ANNOTATION TO THE 'bus' FIELD
  @JsonKey(fromJson: _busFromJson)
  final Bus? bus;

  @JsonKey(name: 'invoice_url')
  final String? invoiceUrl;

  Subscription({
    required this.id,
    required this.code,
    required this.subscriptionDate,
    required this.child,
    required this.routePoints,
    required this.departureTime,
    required this.returnTime,
    required this.bus,
    this.invoiceUrl,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionToJson(this);
}