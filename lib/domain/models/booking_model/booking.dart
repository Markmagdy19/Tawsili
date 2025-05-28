import 'package:json_annotation/json_annotation.dart';
import 'package:tawsilii/domain/models/ride_summary.dart';
import '../driver_model/driver.dart';

part 'booking.g.dart';

@JsonSerializable()
class Booking {
  final String id;
  final DateTime dateTime;
  final String serviceType;
  final String pickupLocation;
  final String dropoffLocation;
  final String status;
  final Driver? driver;
  final RideSummary? summary;

  Booking({
    required this.id,
    required this.dateTime,
    required this.serviceType,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.status,
    this.driver,
    this.summary,
  });

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
  Map<String, dynamic> toJson() => _$BookingToJson(this);
}
