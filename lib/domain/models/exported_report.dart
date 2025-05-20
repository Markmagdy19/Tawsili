import 'package:json_annotation/json_annotation.dart';

part 'exported_report.g.dart';

@JsonSerializable()
class ExportedReport {
  final String type;
  final DateTime generatedAt;
  final String fileUrl;

  ExportedReport({
    required this.type,
    required this.generatedAt,
    required this.fileUrl,
  });

  factory ExportedReport.fromJson(Map<String, dynamic> json) =>
      _$ExportedReportFromJson(json);
  Map<String, dynamic> toJson() => _$ExportedReportToJson(this);
}
