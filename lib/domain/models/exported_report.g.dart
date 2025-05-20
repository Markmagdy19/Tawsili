// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedReport _$ExportedReportFromJson(Map<String, dynamic> json) =>
    ExportedReport(
      type: json['type'] as String,
      generatedAt: DateTime.parse(json['generatedAt'] as String),
      fileUrl: json['fileUrl'] as String,
    );

Map<String, dynamic> _$ExportedReportToJson(ExportedReport instance) =>
    <String, dynamic>{
      'type': instance.type,
      'generatedAt': instance.generatedAt.toIso8601String(),
      'fileUrl': instance.fileUrl,
    };
