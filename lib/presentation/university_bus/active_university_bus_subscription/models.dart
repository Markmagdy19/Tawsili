import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

@JsonSerializable()
class SubscriptionResponse {
  final String message;
  final bool status;
  final SubscriptionData data;

  SubscriptionResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionResponseToJson(this);
}

@JsonSerializable()
class SubscriptionData {
  final UniSubscription subscription;

  SubscriptionData({required this.subscription});

  factory SubscriptionData.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionDataFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionDataToJson(this);
}

@JsonSerializable()
class UniSubscription {
  final int id;
  final String code;
  @JsonKey(name: 'subscription_date')
  final String subscriptionDate;
  @JsonKey(name: 'subscription_renewal_date')
  final String subscriptionRenewalDate;
  // Removed routeId, routeName, routePoints, and schedule from here
  // because they are now nested within departure_route and return_route

  @JsonKey(name: 'departure_route')
  final RouteDetails departureRoute; // New field for departure route
  @JsonKey(name: 'return_route')
  final RouteDetails returnRoute; // New field for return route

  @JsonKey(name: 'subscription_fees')
  final double subscriptionFees;
  final double discount;
  final double? total;
  @JsonKey(name: 'invoice_url')
  final String? invoiceUrl;

  UniSubscription({
    required this.id,
    required this.code,
    required this.subscriptionDate,
    required this.subscriptionRenewalDate,
    required this.departureRoute, // Make required
    required this.returnRoute, // Make required
    required this.subscriptionFees,
    required this.discount,
    this.total,
    this.invoiceUrl,
  });

  factory UniSubscription.fromJson(Map<String, dynamic> json) =>
      _$UniSubscriptionFromJson(json);

  Map<String, dynamic> toJson() => _$UniSubscriptionToJson(this);

  // Helper to get weekdays from schedule for UI (now using departureRoute's schedule)
  List<String> get weekdays {
    List<String> days = [];
    if (departureRoute.schedule.sunday != null) days.add('sunday');
    if (departureRoute.schedule.monday != null) days.add('monday');
    if (departureRoute.schedule.tuesday != null) days.add('tuesday');
    if (departureRoute.schedule.wednesday != null) days.add('wednesday');
    if (departureRoute.schedule.thursday != null) days.add('thursday');
    if (departureRoute.schedule.friday != null) days.add('friday');
    if (departureRoute.schedule.saturday != null) days.add('saturday');
    return days;
  }
}

// New class to represent the structure of 'departure_route' and 'return_route'
@JsonSerializable()
class RouteDetails {
  final int id;
  final String name;
  final List<RoutePoint> points;
  final Schedule schedule;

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
  final double? lng;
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

@JsonSerializable()
class Schedule {
  @JsonKey(name: 'sunday')
  final String? sunday; // Changed to String?
  @JsonKey(name: 'monday')
  final String? monday; // Changed to String?
  @JsonKey(name: 'tuesday')
  final String? tuesday; // Changed to String?
  @JsonKey(name: 'wednesday')
  final String? wednesday; // Changed to String?
  @JsonKey(name: 'thursday')
  final String? thursday; // Changed to String?
  @JsonKey(name: 'friday')
  final String? friday; // Changed to String?
  @JsonKey(name: 'saturday')
  final String? saturday; // Changed to String?

  Schedule({
    this.sunday,
    this.monday,
    this.tuesday,
    this.wednesday,
    this.thursday,
    this.friday,
    this.saturday,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) =>
      _$ScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleToJson(this);

  String? getDaySchedule(String day) { // Changed return type to String?
    switch (day.toLowerCase()) {
      case 'sunday': return sunday;
      case 'monday': return monday;
      case 'tuesday': return tuesday;
      case 'wednesday': return wednesday;
      case 'thursday': return thursday;
      case 'friday': return friday;
      case 'saturday': return saturday;
      default: return null;
    }
  }
}

// DaySchedule is no longer directly used within Schedule for parsing the top-level
// "schedule" object in the JSON, but might be used elsewhere or for different
// nested structures if needed. Given the provided JSON, it's not directly applicable
// to the schedule within departure_route or return_route.
// If DaySchedule is still needed for other parts of your app that use 'departure'
// and 'returns' as sub-fields, keep it. Otherwise, it can be removed if not used.
@JsonSerializable()
class DaySchedule {
  final String departure;
  final String? returns;

  DaySchedule({required this.departure, this.returns});

  factory DaySchedule.fromJson(Map<String, dynamic> json) =>
      _$DayScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$DayScheduleToJson(this);
}