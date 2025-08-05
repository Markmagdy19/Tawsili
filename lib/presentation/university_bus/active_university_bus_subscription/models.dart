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
  final String status; // Added the status field
  @JsonKey(name: 'subscription_date')
  final String subscriptionDate;
  @JsonKey(name: 'subscription_renewal_date')
  final String subscriptionRenewalDate;

  @JsonKey(name: 'departure_route')
  final RouteDetails departureRoute;
  @JsonKey(name: 'return_route')
  final RouteDetails returnRoute;

  @JsonKey(name: 'subscription_fees')
  final double subscriptionFees;
  final double discount;
  final double? total;
  @JsonKey(name: 'invoice_url')
  final String? invoiceUrl;
  @JsonKey(name: 'cancelled_at')
  final String? cancelledAt; // Added cancelledAt field

  UniSubscription({
    required this.id,
    required this.code,
    required this.status, // Added to constructor
    required this.subscriptionDate,
    required this.subscriptionRenewalDate,
    required this.departureRoute,
    required this.returnRoute,
    required this.subscriptionFees,
    required this.discount,
    this.total,
    this.invoiceUrl,
    this.cancelledAt, // Added to constructor
  });

  factory UniSubscription.fromJson(Map<String, dynamic> json) =>
      _$UniSubscriptionFromJson(json);

  Map<String, dynamic> toJson() => _$UniSubscriptionToJson(this);

  // Helper to get weekdays from schedule for UI (now using departureRoute's schedule)
  List<String> get weekdays {
    List<String> days = [];
    if (departureRoute.schedule.alAhad != null) days.add('sunday');
    if (departureRoute.schedule.alIthnain != null) days.add('monday');
    if (departureRoute.schedule.athThulatha != null) days.add('tuesday');
    if (departureRoute.schedule.alArbaa != null) days.add('wednesday');
    if (departureRoute.schedule.alKhamis != null) days.add('thursday');
    if (departureRoute.schedule.alJumah != null) days.add('friday');
    if (departureRoute.schedule.asSabt != null) days.add('saturday');
    return days;
  }
}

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
  @JsonKey(name: 'الأحد')
  final String? alAhad;
  @JsonKey(name: 'الإثنين')
  final String? alIthnain;
  @JsonKey(name: 'الثلاثاء')
  final String? athThulatha;
  @JsonKey(name: 'الأربعاء')
  final String? alArbaa;
  @JsonKey(name: 'الخميس')
  final String? alKhamis;
  @JsonKey(name: 'الجمعة')
  final String? alJumah;
  @JsonKey(name: 'السبت')
  final String? asSabt;

  Schedule({
    this.alAhad,
    this.alIthnain,
    this.athThulatha,
    this.alArbaa,
    this.alKhamis,
    this.alJumah,
    this.asSabt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) =>
      _$ScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$ScheduleToJson(this);

  String? getDaySchedule(String day) {
    switch (day.toLowerCase()) {
      case 'sunday':
        return alAhad;
      case 'monday':
        return alIthnain;
      case 'tuesday':
        return athThulatha;
      case 'wednesday':
        return alArbaa;
      case 'thursday':
        return alKhamis;
      case 'friday':
        return alJumah;
      case 'saturday':
        return asSabt;
      default:
        return null;
    }
  }
}

@JsonSerializable()
class DaySchedule {
  final String departure;
  final String? returns;

  DaySchedule({required this.departure, this.returns});

  factory DaySchedule.fromJson(Map<String, dynamic> json) =>
      _$DayScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$DayScheduleToJson(this);
}