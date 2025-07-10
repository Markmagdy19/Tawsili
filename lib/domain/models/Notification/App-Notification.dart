// import 'package:json_annotation/json_annotation.dart';
//
// part 'App-Notification.g.dart';
//
// @JsonSerializable()
// class AppNotificationApiModel {
//   final int id;
//   final String title;
//   final String body;
//   final String nType;
//   final NotificationDetailData nData;
//   final bool isSeen;
//   final String? data; // Can be empty string, so nullable
//   final String? message; // Can be empty string, so nullable
//
//   AppNotificationApiModel({
//     required this.id,
//     required this.title,
//     required this.body,
//     required this.nType,
//     required this.nData,
//     required this.isSeen,
//     this.data,
//     this.message,
//   });
//
//   factory AppNotificationApiModel.fromJson(Map<String, dynamic> json) =>
//       _$AppNotificationApiModelFromJson(json);
//   Map<String, dynamic> toJson() => _$AppNotificationApiModelToJson(this);
// }
