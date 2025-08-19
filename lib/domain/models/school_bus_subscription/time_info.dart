// lib/domain/models/time_info.dart

import 'package:json_annotation/json_annotation.dart';

part 'time_info.g.dart';

@JsonSerializable()
class TimeInfo {
  @JsonKey(name: 'address_id')
  final int addressId;
  final String time;

  TimeInfo({required this.addressId, required this.time});

  factory TimeInfo.fromJson(Map<String, dynamic> json) => _$TimeInfoFromJson(json);
  Map<String, dynamic> toJson() => _$TimeInfoToJson(this);
}