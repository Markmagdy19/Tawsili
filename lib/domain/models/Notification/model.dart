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
      message: json['message'] as String, // Ensure type safety
      status: json['status'] as bool,     // Ensure type safety
      data: NotificationData.fromJson(json['data'] as Map<String, dynamic>), // Ensure type safety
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
      notifications: (json['notifications'] as List<dynamic>) // Explicitly cast to List<dynamic>
          .map((e) => AppNotificationApiModel.fromJson(e as Map<String, dynamic>)) // Cast each element
          .toList(),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>), // Ensure type safety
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
  final String? data; // As per JSON, this is an empty string, so String? is appropriate.
  final String? message; // As per JSON, this duplicates 'body', so String? is appropriate.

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
      id: json['id'] as int, // Ensure type safety
      data: json['data'] as String?, // Explicitly cast to String?
      title: json['title'] as String, // Ensure type safety
      body: json['body'] as String,   // Ensure type safety
      message: json['message'] as String?, // Explicitly cast to String?
      nType: json['n_type'] as String, // Ensure type safety
      nData: NotificationDetailData.fromJson(json['n_data'] as Map<String, dynamic>), // Ensure type safety
      isSeen: json['isSeen'] as bool, // Ensure type safety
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
      id: json['id'] as int,             // Ensure type safety
      title: json['title'] as String,   // Ensure type safety
      body: json['body'] as String,     // Ensure type safety
      icon: json['icon'] as String,     // Ensure type safety
      createdAt: json['created_at'] as String, // Ensure type safety
      backgroundColorHex: json['background_color'] as String, // Ensure type safety
      textColorHex: json['text_color'] as String, // Ensure type safety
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
      total: json['total'] as int,       // Ensure type safety
      perPage: json['per_page'] as int, // Ensure type safety
      currentPage: json['current_page'] as int, // Ensure type safety
      lastPage: json['last_page'] as int,     // Ensure type safety
    );
  }
}