// import 'dart:ui';
//
// import 'package:json_annotation/json_annotation.dart';
//
// import 'package:hexcolor/hexcolor.dart'; // For parsing hex colors
//
// part 'Notification-response.g.dart';
//
// @JsonSerializable()
// class NotificationDetailData {
//   final int id;
//   final String title;
//   final String body;
//   final String icon;
//   final String createdAt;
//   final String backgroundColorHex;
//   final String textColorHex;
//
//
//
//   Color get backgroundColor {
//     // Remove the alpha prefix if present, then parse
//     if (backgroundColorHex.startsWith('#1F')) {
//       return HexColor(backgroundColorHex.replaceFirst('#1F', '#FF'));
//     }
//     return HexColor(backgroundColorHex);
//   }
//
//   Color get textColor {
//     // Remove the alpha prefix if present, then parse
//     if (textColorHex.startsWith('#1F')) {
//       return HexColor(textColorHex.replaceFirst('#1F', '#FF'));
//     }
//     return HexColor(textColorHex);
//   }
//
//
//
//
//   NotificationDetailData({
//     required this.id,
//     required this.title,
//     required this.body,
//     required this.icon,
//     required this.createdAt,
//     required this.backgroundColorHex,
//     required this.textColorHex,
//   });
//
//   factory NotificationDetailData .fromJson(Map<String, dynamic> json) =>
//       _$NotificationDetailData FromJson(json);
//   Map<String, dynamic> toJson() => _$NotificationDetailData ToJson(this);
// }
