// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Package _$PackageFromJson(Map<String, dynamic> json) => Package(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  price: (json['price'] as num).toDouble(),
  pickupLocation: json['pickupLocation'] as String,
  dropoffLocation: json['dropoffLocation'] as String,
  pickupTime: json['pickupTime'] as String,
  dropoffTime: json['dropoffTime'] as String,
);

Map<String, dynamic> _$PackageToJson(Package instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'price': instance.price,
  'pickupLocation': instance.pickupLocation,
  'dropoffLocation': instance.dropoffLocation,
  'pickupTime': instance.pickupTime,
  'dropoffTime': instance.dropoffTime,
};
