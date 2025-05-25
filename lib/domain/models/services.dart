import 'package:json_annotation/json_annotation.dart';

part 'services.g.dart';

@JsonSerializable()
class Service {
  final String title;
  final String icon; // Optional: could be an icon name or URL
  final String id;

  Service({required this.title, required this.icon, required this.id});


  factory Service.fromJson(Map<String, dynamic> json) =>
      _$ServiceFromJson(json);
  Map<String, dynamic> toJson() => _$ServiceToJson(this);
}
