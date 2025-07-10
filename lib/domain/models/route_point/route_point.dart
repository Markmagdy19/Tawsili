import 'package:json_annotation/json_annotation.dart';

part 'route_point.g.dart';

@JsonSerializable()
class RoutePoint {
  final String id;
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
