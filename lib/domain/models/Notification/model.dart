import 'package:flutter/material.dart'; // For Color
import 'package:hexcolor/hexcolor.dart'; // For parsing hex colors


class NotificationResponse {
  final String message;
  final bool status;
  final NotificationData data;

  NotificationResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      message: json['message'],
      status: json['status'],
      data: NotificationData.fromJson(json['data']),
    );
  }
}

class NotificationData {
  final List<AppNotificationApiModel> notifications;
  final Pagination pagination;

  NotificationData({
    required this.notifications,
    required this.pagination,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      notifications: (json['notifications'] as List)
          .map((e) => AppNotificationApiModel.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class AppNotificationApiModel {
  final int id;
  final String title;
  final String body;
  final String nType;
  final NotificationDetailData nData;
  final bool isSeen;
  final String? data; // Can be empty string, so nullable
  final String? message; // Can be empty string, so nullable

  AppNotificationApiModel({
    required this.id,
    required this.title,
    required this.body,
    required this.nType,
    required this.nData,
    required this.isSeen,
    this.data,
    this.message,
  });

  factory AppNotificationApiModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationApiModel(
      id: json['id'],
      data: json['data'],
      title: json['title'],
      body: json['body'],
      message: json['message'],
      nType: json['n_type'],
      nData: NotificationDetailData.fromJson(json['n_data']),
      isSeen: json['isSeen'],
    );
  }
}

class NotificationDetailData {
  final int id;
  final String title;
  final String body;
  final String icon;
  final String createdAt;
  final String backgroundColorHex;
  final String textColorHex;

  Color get backgroundColor {
    // HexColor expects #AARRGGBB or #RRGGBB.
    // The API provides #1F4285F4 where 1F is alpha.
    // To ensure full opacity, replace '1F' with 'FF' or ensure it's 'FF'
    // if the original hex string contains an alpha component.
    String cleanHex = backgroundColorHex.replaceFirst('#', '');
    if (cleanHex.length == 8 && cleanHex.startsWith('1F')) {
      cleanHex = 'FF' + cleanHex.substring(2); // Change alpha to FF (opaque)
    } else if (cleanHex.length == 6) {
      cleanHex = 'FF' + cleanHex; // Add full alpha if only RGB is provided
    }
    return HexColor(cleanHex);
  }

  Color get textColor {
    String cleanHex = textColorHex.replaceFirst('#', '');
    if (cleanHex.length == 8 && cleanHex.startsWith('1F')) {
      cleanHex = 'FF' + cleanHex.substring(2);
    } else if (cleanHex.length == 6) {
      cleanHex = 'FF' + cleanHex;
    }
    return HexColor(cleanHex);
  }


  NotificationDetailData({
    required this.id,
    required this.title,
    required this.body,
    required this.icon,
    required this.createdAt,
    required this.backgroundColorHex,
    required this.textColorHex,
  });

  factory NotificationDetailData.fromJson(Map<String, dynamic> json) {
    return NotificationDetailData(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      icon: json['icon'],
      createdAt: json['created_at'],
      backgroundColorHex: json['background_color'],
      textColorHex: json['text_color'],
    );
  }
}

class Pagination {
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  Pagination({
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'],
      perPage: json['per_page'],
      currentPage: json['current_page'],
      lastPage: json['last_page'],
    );
  }
}