// lib/presentation/Notifications/Notification_screen.dart (Corrected)

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:tawsilii/presentation/Notifications/Api-service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Authentication/Login/auth_service-login.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import '../../domain/models/Notification/model.dart';

final notificationApiServiceProvider = Provider<NotificationApiService>((ref) {
  final authService = ref.watch(authServiceProvider);
  return NotificationApiService(authService);
});

enum NotificationType {
  subscribed,
  subscriptionExpired,
  subscriptionCancelled,
  upcomingRide,
  vehicleOnWay,
  driverMessage,
  arrivedDestination,
  unknown,
  public,
}

class AppNotification {
  final String notificationId;
  final NotificationType type;
  final String title;
  final String body;
  final String time;
  final Color? backgroundColor;
  final String? imageAsset; // For icons from asset folder
  final String? iconEmoji;   // --- FIX: Added for emoji icons from API ---
  final List<String>? actions;
  final String? routeName;
  final NotificationDetailData? nData;

  AppNotification({
    required this.notificationId,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.backgroundColor,
    this.imageAsset,
    this.iconEmoji, // Added to constructor
    this.actions,
    this.routeName,
    this.nData,
  });

  factory AppNotification.fromFirebaseMessage(RemoteMessage message) {
    NotificationType type = NotificationType.unknown;
    Color? bgColor;
    String? imageAsset;
    List<String>? notificationActions;
    String? routeName;

    imageAsset = message.data['image_asset'];
    routeName = message.data['route_name'];

    switch (message.data['notification_type']) {
      case 'subscribed':
        type = NotificationType.subscribed;
        break;
      case 'subscription_expired':
        type = NotificationType.subscriptionExpired;
        bgColor = ColorManager.redNotification;
        break;
    // ... other cases
      default:
        type = NotificationType.unknown;
    }

    String formatTime(DateTime time) {
      final now = DateTime.now();
      final difference = now.difference(time);
      if (difference.inMinutes < 1) return "Just now";
      if (difference.inHours < 1) return "${difference.inMinutes}m ago";
      if (difference.inDays < 1) return "${difference.inHours}h ago";
      if (difference.inDays < 7) return "${difference.inDays}d ago";
      return "${time.day}/${time.month}/${time.year}";
    }

    return AppNotification(
      notificationId: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      title: message.notification?.title ?? "No Title",
      body: message.notification?.body ?? "No Body",
      time: formatTime(message.sentTime ?? DateTime.now()),
      backgroundColor: bgColor,
      imageAsset: imageAsset,
      actions: notificationActions,
      routeName: routeName,
      nData: null,
    );
  }

  factory AppNotification.fromApiModel(AppNotificationApiModel apiModel) {
    NotificationType type = NotificationType.unknown;
    List<String>? notificationActions;

    switch (apiModel.nType) {
      case 'subscription':
        if (apiModel.title.contains("subscribed")) type = NotificationType.subscribed;
        else if (apiModel.title.contains("Cancelled")) type = NotificationType.subscriptionCancelled;
        else type = NotificationType.unknown;
        break;
      case 'message':
        type = NotificationType.driverMessage;
        break;
      case 'active_ride':
        type = NotificationType.vehicleOnWay;
        break;
      case 'upcoming_ride':
        type = NotificationType.upcomingRide;
        notificationActions = ['Reschedule', 'Cancel'];
        break;
      case 'ride':
        type = NotificationType.arrivedDestination;
        break;
      case 'public':
        type = NotificationType.public;
        break;
      default:
        type = NotificationType.unknown;
    }

    String formatTime(String timeString) {
      try {
        final dateTime = DateTime.parse(timeString);
        final now = DateTime.now();
        final difference = now.difference(dateTime);

        if (difference.inMinutes < 1) return "Just now";
        if (difference.inHours < 1) return "${difference.inMinutes}m ago";
        if (difference.inDays < 1) return "${difference.inHours}h ago";
        if (difference.inDays < 7) return "${difference.inDays}d ago";
        return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
      } catch (e) {
        return timeString; // Fallback to raw string if parsing fails
      }
    }

    return AppNotification(
      // --- FIX: `apiModel.id` is now correctly typed as String, no `toString()` needed ---
      notificationId: apiModel.id,
      type: type,
      title: apiModel.title,
      body: apiModel.body,
      time: formatTime(apiModel.nData.createdAt),
      backgroundColor: apiModel.nData.backgroundColor,
      // --- FIX: Populate `iconEmoji` from API data instead of incorrectly using it as an asset ---
      iconEmoji: apiModel.nData.icon,
      imageAsset: null, // API model does not provide a direct image asset path
      actions: notificationActions,
      routeName: null,
      nData: apiModel.nData,
    );
  }
}

class NotificationScreen extends ConsumerStatefulWidget {
  final RemoteMessage? initialMessage;
  const NotificationScreen({super.key, this.initialMessage});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;
  int _currentPage = 1;
  // ... rest of the state class is unchanged

  @override
  void initState() {
    super.initState();
    _initializeFirebaseAndLoadNotifications();
    _setupFirebaseMessaging();
  }

  // ... dispose method is unchanged

  Future<void> _initializeFirebaseAndLoadNotifications() async {
    // Ensure this is called only once.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }

    await _fetchNotificationsFromApi();

    if (widget.initialMessage != null) {
      setState(() {
        _notifications.insert(0, AppNotification.fromFirebaseMessage(widget.initialMessage!));
      });
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchNotificationsFromApi() async {
    final apiService = ref.read(notificationApiServiceProvider);
    try {
      final apiResponse = await apiService.getNotifications(page: _currentPage);
      if (mounted) {
        setState(() {
          _notifications.clear(); // Clears previous notifications on fetch
          if (apiResponse.status && apiResponse.data.notifications.isNotEmpty) {
            _notifications.addAll(apiResponse.data.notifications
                .map((apiModel) => AppNotification.fromApiModel(apiModel))
                .toList());
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching notifications: $e')),
        );
      }
    }
  }

  void _setupFirebaseMessaging() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (mounted) {
        setState(() {
          _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
        });
      }
    });

    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null && mounted) {
        setState(() {
          _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
        });
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (mounted) {
        setState(() {
          _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, Routes.HomeRoute),
        ),
        title: const Text("Notifications", style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 25)),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? const Center(child: Text("No notifications yet."))
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return NotificationCard(notification: notification);
        },
      ),
    );
  }
}

class NotificationCard extends ConsumerWidget {
  final AppNotification notification;
  const NotificationCard({super.key, required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color? cardTextColor = notification.nData?.textColor;

    return InkWell(
      onTap: () async {
        final apiService = ref.read(notificationApiServiceProvider);
        try {
          // The notificationId is now correctly a String from both sources
          await apiService.updateNotificationSeenStatus(notification.notificationId);
          print('Successfully marked notification ${notification.notificationId} as seen.');
        } catch (e) {
          print('Failed to mark notification as seen: $e');
        }

        if (notification.routeName != null && notification.routeName!.isNotEmpty) {
          Navigator.of(context).pushNamed(notification.routeName!);
        } else {
          // Navigation logic remains the same
          switch (notification.type) {
            case NotificationType.subscribed:
            case NotificationType.subscriptionExpired:
            case NotificationType.subscriptionCancelled:
              Navigator.of(context).pushNamed(Routes.PrivCardetailsRoute, arguments: notification);
              break;
          // ... other navigation cases
            default:
              print('No specific navigation defined for this notification type: ${notification.type}');
              break;
          }
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        color: notification.backgroundColor ?? ColorManager.BlueNotification,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- FIX: Logic to handle both image assets and emoji icons ---
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: (notification.imageAsset != null && notification.imageAsset!.isNotEmpty)
                        ? ClipOval(
                      child: Image.asset(
                        notification.imageAsset!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.notifications, size: 24),
                      ),
                    )
                        : (notification.iconEmoji != null && notification.iconEmoji!.isNotEmpty)
                        ? Text(
                      notification.iconEmoji!,
                      style: const TextStyle(fontSize: 24),
                    )
                        : const Icon(Icons.notifications, size: 24),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.title,
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: cardTextColor ?? Colors.black87),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          notification.body,
                          style: TextStyle(fontSize: 14, color: cardTextColor?.withOpacity(0.8) ?? Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    notification.time,
                    style: TextStyle(fontSize: 12, color: cardTextColor?.withOpacity(0.7) ?? Colors.grey.shade500),
                  ),
                ],
              ),
              if (notification.actions != null && notification.actions!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: notification.actions!.map((action) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: OutlinedButton(
                          onPressed: () => print('$action button pressed for ${notification.title}'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: cardTextColor ?? Colors.blue,
                            side: BorderSide(color: cardTextColor ?? Colors.blue),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          child: Text(action),
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}