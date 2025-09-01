import 'package:tawsilii/domain/models/school_bus_subscription/time_info.dart';

import 'package:json_annotation/json_annotation.dart';
import '../Bus/Bus.dart';
import '../child/child.dart';
import '../route_point/route_point.dart';
part 'subscription.g.dart';

Bus? _busFromJson(dynamic json) {
  if (json is Map<String, dynamic>) {
    return Bus.fromJson(json);
  }
  // Add a check for an empty string and return null.
  if (json is String && json.isEmpty) {
    return null;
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
  @JsonKey(name: 'points')
  final List<RoutePoint>? routePoints;
  final List<TimeInfo>? time;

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
 this.time,
    required this.bus,
    this.invoiceUrl,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionToJson(this);
}