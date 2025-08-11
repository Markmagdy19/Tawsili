import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

@JsonSerializable()
class SubscriptionsResponse {
  final String message;
  final bool status;
  final UniSubscription data;

  SubscriptionsResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory SubscriptionsResponse.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionsResponseToJson(this);
}

@JsonSerializable()
class UniSubscription {
  final int id;
  @JsonKey(name: 'service_type')
  final String serviceType;
  final String code;
  final String status;
  @JsonKey(name: 'subscription_date')
  final String subscriptionDate;
  @JsonKey(name: 'subscription_renewal_date')
  final String subscriptionRenewalDate;

  @JsonKey(name: 'departure_route')
  final RouteDetails departureRoute;
  @JsonKey(name: 'return_route')
  final RouteDetails returnRoute;

  @JsonKey(name: 'subscription_fees')
  final int subscriptionFees;
  final int discount;
  final int total;
  @JsonKey(name: 'invoice_url')
  final String invoiceUrl;

  UniSubscription({
    required this.id,
    required this.serviceType,
    required this.code,
    required this.status,
    required this.subscriptionDate,
    required this.subscriptionRenewalDate,
    required this.departureRoute,
    required this.returnRoute,
    required this.subscriptionFees,
    required this.discount,
    required this.total,
    required this.invoiceUrl,
  });

  factory UniSubscription.fromJson(Map<String, dynamic> json) =>
      _$UniSubscriptionFromJson(json);

  Map<String, dynamic> toJson() => _$UniSubscriptionToJson(this);
}

@JsonSerializable()
class RouteDetails {
  final int id;
  final String name;
  final List<RoutePoint> points;
  final Map<String, String> schedule;

  RouteDetails({
    required this.id,
    required this.name,
    required this.points,
    required this.schedule,
  });

  factory RouteDetails.fromJson(Map<String, dynamic> json) =>
      _$RouteDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$RouteDetailsToJson(this);
}

@JsonSerializable()
class RoutePoint {
  final int id;
  final String address;
  final double lng;
  final double lat;

  RoutePoint({
    required this.id,
    required this.address,
    required this.lng,
    required this.lat,
  });

  factory RoutePoint.fromJson(Map<String, dynamic> json) =>
      _$RoutePointFromJson(json);

  Map<String, dynamic> toJson() => _$RoutePointToJson(this);
}