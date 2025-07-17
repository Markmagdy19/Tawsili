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
  @JsonKey(name: 'route_id')
  final int routeId;
  @JsonKey(name: 'route_name')
  final String routeName;
  @JsonKey(name: 'route_points')
  final List<RoutePoint> routePoints;
  final Schedule schedule;
  @JsonKey(name: 'subscription_fees')
  final double subscriptionFees;
  final double discount;
  final double total;
  @JsonKey(name: 'invoice_url')
  final String invoiceUrl;

  UniSubscription({
    required this.id,
    required this.code,
    required this.subscriptionDate,
    required this.subscriptionRenewalDate,
    required this.routeId,
    required this.routeName,
    required this.routePoints,
    required this.schedule,
    required this.subscriptionFees,
    required this.discount,
    required this.total,
    required this.invoiceUrl,
  });

  factory UniSubscription.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionToJson(this);

  // Helper to get weekdays from schedule for UI
  List<String> get weekdays {
    List<String> days = [];
    if (schedule.sunday != null) days.add('sunday');
    if (schedule.monday != null) days.add('monday');
    if (schedule.tuesday != null) days.add('tuesday');
    if (schedule.wednesday != null) days.add('wednesday');
    if (schedule.thursday != null) days.add('thursday');
    if (schedule.friday != null) days.add('friday');
    if (schedule.saturday != null) days.add('saturday');
    return days;
  }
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

@JsonSerializable()
class Schedule {
  @JsonKey(name: 'sunday')
  final DaySchedule? sunday;
  @JsonKey(name: 'monday')
  final DaySchedule? monday;
  @JsonKey(name: 'tuesday')
  final DaySchedule? tuesday;
  @JsonKey(name: 'wednesday')
  final DaySchedule? wednesday;
  @JsonKey(name: 'thursday')
  final DaySchedule? thursday;
  @JsonKey(name: 'friday')
  final DaySchedule? friday;
  @JsonKey(name: 'saturday')
  final DaySchedule? saturday;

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

  DaySchedule? getDaySchedule(String day) {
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

@JsonSerializable()
class DaySchedule {
  final String departure;
  final String? returns; // Changed to 'returns' as 'return' is a reserved keyword

  DaySchedule({required this.departure, this.returns});

  factory DaySchedule.fromJson(Map<String, dynamic> json) =>
      _$DayScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$DayScheduleToJson(this);
}