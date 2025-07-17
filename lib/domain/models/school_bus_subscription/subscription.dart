import 'package:json_annotation/json_annotation.dart';
import '../Bus/Bus.dart';
import '../child/child.dart';
import '../route_point/route_point.dart';
part 'subscription.g.dart';


@JsonSerializable()
class Subscription {
  final int id;
  final String? code;
  final String? subscriptionDate;
  final Child? child;
  final List<RoutePoint>? routePoints;
  final String? departureTime;
  final String? returnTime;
  final Bus? bus;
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
