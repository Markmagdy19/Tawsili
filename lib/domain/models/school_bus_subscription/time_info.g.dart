// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeInfo _$TimeInfoFromJson(Map<String, dynamic> json) => TimeInfo(
  addressId: (json['address_id'] as num).toInt(),
  time: json['time'] as String,
);

Map<String, dynamic> _$TimeInfoToJson(TimeInfo instance) => <String, dynamic>{
  'address_id': instance.addressId,
  'time': instance.time,
};
