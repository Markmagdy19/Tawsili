// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Bus.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Bus _$BusFromJson(Map<String, dynamic> json) => Bus(
  plateNumber: json['plateNumber'] as String?,
  plateLetter: json['plateLetter'] as String?,
  make: json['make'] as String?,
  model: json['model'] as String?,
  color: json['color'] as String?,
  picture: json['picture'] as String?,
);

Map<String, dynamic> _$BusToJson(Bus instance) => <String, dynamic>{
  'plateNumber': instance.plateNumber,
  'plateLetter': instance.plateLetter,
  'make': instance.make,
  'model': instance.model,
  'color': instance.color,
  'picture': instance.picture,
};
