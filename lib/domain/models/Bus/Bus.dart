import 'package:json_annotation/json_annotation.dart';

part 'Bus.g.dart';

@JsonSerializable()
class Bus {
  final String? plateNumber;
  final String? plateLetter;
  final String? make;
  final String? model;
  final String? color;
  final String? picture;



  Bus({
     this.plateNumber,
     this.plateLetter,
     this.make,
     this.model,
     this.color,
     this.picture,
  });

  factory Bus.fromJson(Map<String, dynamic> json) =>
      _$BusFromJson(json);
  Map<String, dynamic> toJson() => _$BusToJson(this);
}
