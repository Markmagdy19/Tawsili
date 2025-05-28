import 'package:json_annotation/json_annotation.dart';

part 'driver.g.dart';

@JsonSerializable()
class Driver {
  final String id;
  final String name;
  final String vehicleInfo;
  final String contact;

  Driver({
    required this.id,
    required this.name,
    required this.vehicleInfo,
    required this.contact,
  });

  factory Driver.fromJson(Map<String, dynamic> json) =>
      _$DriverFromJson(json);
  Map<String, dynamic> toJson() => _$DriverToJson(this);
}
