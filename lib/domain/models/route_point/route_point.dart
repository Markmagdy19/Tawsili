import 'package:json_annotation/json_annotation.dart';

part 'route_point.g.dart';

@JsonSerializable()
class RoutePoint {
  final int id;
  final String? address;
  final double? lng;
  final double? lat;

  RoutePoint({
    required this.id,
     this.address,
     this.lng,
     this.lat,
  });

  factory RoutePoint.fromJson(Map<String, dynamic> json) =>
      _$RoutePointFromJson(json);
  Map<String, dynamic> toJson() => _$RoutePointToJson(this);
}
