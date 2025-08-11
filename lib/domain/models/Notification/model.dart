// lib/domain/models/Notification/model.dart

import 'package:flutter/material.dart';

// Helper function to safely parse colors from hex strings (e.g., "#AARRGGBB")
Color? _parseColor(String? colorString) {
  if (colorString == null || colorString.isEmpty) return null;

  final buffer = StringBuffer();
  if (colorString.length == 7) {
    buffer.write('ff'); // Add full alpha if only RGB is provided (e.g., #RRGGBB)
  }
  buffer.write(colorString.replaceFirst('#', ''));

  try {
    return Color(int.parse(buffer.toString(), radix: 16));
  } catch (e) {
    print('Error parsing color: $colorString');
    return null; // Return null on parsing error
  }
}

// Main response object from the API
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
      message: json['message'] ?? 'No message provided',
      status: json['status'] ?? false,
      data: NotificationData.fromJson(json['data'] ?? {}),
    );
  }
}

// Contains the list of notifications and pagination info
class NotificationData {
  final List<AppNotificationApiModel> notifications;
  final Pagination pagination;

  NotificationData({
    required this.notifications,
    required this.pagination,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    var notificationList = json['notifications'] as List?;
    List<AppNotificationApiModel> notifications = notificationList != null
        ? notificationList.map((i) => AppNotificationApiModel.fromJson(i)).toList()
        : [];

    return NotificationData(
      notifications: notifications,
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

// The model for a single notification item from the API
class AppNotificationApiModel {
  // --- FIX: The ID from the API is a String, not an int. Changed type to String. ---
  final String id;
  final String title;
  final String body;
  final String nType;
  final NotificationDetailData nData;
  final int isSeen;

  AppNotificationApiModel({
    required this.id,
    required this.title,
    required this.body,
    required this.nType,
    required this.nData,
    required this.isSeen,
  });

  factory AppNotificationApiModel.fromJson(Map<String, dynamic> json) {
    // This is the core of the fix. The API sends `id` as a string ("1", "2", etc.).
    // We now correctly parse it as a String to prevent the cast error.
    return AppNotificationApiModel(
      id: json['id']?.toString() ?? '', // Safely parse the ID as a String.
      title: json['title'] ?? 'No Title',
      body: json['body'] ?? 'No Body',
      nType: json['n_type'] ?? 'unknown',
      nData: NotificationDetailData.fromJson(json['n_data'] ?? {}),
      isSeen: json['isSeen'] ?? 0,
    );
  }
}

// The model for the nested 'n_data' object
class NotificationDetailData {
  final String icon;
  final Color? backgroundColor;
  final Color? textColor;
  final int id;
  final String title;
  final String body;
  final String createdAt;

  NotificationDetailData({
    required this.icon,
    this.backgroundColor,
    this.textColor,
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  factory NotificationDetailData.fromJson(Map<String, dynamic> json) {
    return NotificationDetailData(
      icon: json['icon'] ?? '❓',
      backgroundColor: _parseColor(json['background_color']),
      textColor: _parseColor(json['text_color']),
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      body: json['body'] ?? 'No Body',
      createdAt: json['created_at'] ?? '',
    );
  }
}

// The model for the 'pagination' object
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
      total: json['total'] ?? 0,
      perPage: json['per_page'] ?? 0,
      currentPage: json['current_page'] ?? 0,
      lastPage: json['last_page'] ?? 0,
    );
  }
}