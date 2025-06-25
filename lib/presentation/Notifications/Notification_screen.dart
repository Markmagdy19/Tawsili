import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'package:firebase_core/firebase_core.dart'; // Import Firebase Core for initialization
import 'dart:async';

import '../resources/color_manager.dart';
import '../resources/routes_manager.dart'; // Import for StreamSubscription

enum NotificationType {
  subscribed,
  subscriptionExpired,
  subscriptionCancelled,
  upcomingRide,
  vehicleOnWay,
  driverMessage,
  arrivedDestination,
  unknown,
}

class AppNotification {
  final NotificationType type;
  final String title;
  final String body;
  final String time; // e.g., "0:45 am", "10:58 pm"
  final Color? backgroundColor; // Optional: for different card colors
  final String? imageAsset; // Changed from imageUrl (String URL) to imageAsset (String path)
  final List<String>? actions; // Optional: for buttons like "Reschedule", "Cancel"
  final String? routeName;

  AppNotification({
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.backgroundColor,
    this.imageAsset, // Updated to imageAsset
    this.actions,
    this.routeName, // New
  });

  factory AppNotification.fromFirebaseMessage(RemoteMessage message) {
    NotificationType type = NotificationType.unknown;
    Color? bgColor;
    String? imageAsset; // Placeholder for image asset path from FCM data
    List<String>? notificationActions;
    String? routeName; // Placeholder for route name from FCM data

    // Extract image asset path and route name from message.data
    imageAsset = message.data['image_asset']; // Use 'image_asset' key for asset path
    routeName = message.data['route_name']; // Use a consistent key for the route

    switch (message.data['notification_type']) {
      case 'subscribed':
        type = NotificationType.subscribed;
        break;
      case 'subscription_expired':
        type = NotificationType.subscriptionExpired;
        bgColor =ColorManager.redNotification;
        break;
      case 'subscription_cancelled':
        type = NotificationType.subscriptionCancelled;
        bgColor = ColorManager.redNotification;
        break;
      case 'upcoming_ride':
        type = NotificationType.upcomingRide;
        bgColor = ColorManager.BlueNotification;
        notificationActions = ['Reschedule', 'Cancel'];
        break;
      case 'vehicle_on_way':
        type = NotificationType.vehicleOnWay;
        bgColor = ColorManager.BlueNotification;
        break;
      case 'driver_message':
        type = NotificationType.driverMessage;
        bgColor = ColorManager.BlueNotification;
        break;
      case 'arrived_destination':
        type = NotificationType.arrivedDestination;
        bgColor = ColorManager.BlueNotification;
        break;
      default:
        type = NotificationType.unknown;
    }


    // Helper function to format time
    String _formatTime(DateTime time) {
      final now = DateTime.now();
      final difference = now.difference(time);

      if (difference.inMinutes < 1) {
        return "Just now";
      } else if (difference.inHours < 1) {
        return "${difference.inMinutes}m ago";
      } else if (difference.inDays < 1) {
        return "${difference.inHours}h ago";
      } else if (difference.inDays < 7) {
        return "${difference.inDays}d ago";
      } else {
        return "${time.day}/${time.month}/${time.year}"; // Or any other format you prefer
      }
    }








    return AppNotification(
      type: type,
      title: message.notification?.title ?? "No Title",
      body: message.notification?.body ?? "No Body",
      time: _formatTime(message.sentTime ?? DateTime.now()), // Use sentTime or current time
      backgroundColor: bgColor,
      imageAsset: imageAsset,
      actions: notificationActions,
      routeName: routeName,
    );


  }

  // Factory constructor to create AppNotification from Firestore document
  factory AppNotification.fromFirestore(Map<String, dynamic> data) {
    NotificationType type = NotificationType.unknown;
    Color? bgColor;
    String? imageAsset;
    List<String>? notificationActions;
    String? routeName;

    imageAsset = data['image_asset']; // Use 'image_asset' key for asset path
    routeName = data['route_name'];

    switch (data['type']) {
      case 'subscribed':
        type = NotificationType.subscribed;
        break;
      case 'subscription_expired':
        type = NotificationType.subscriptionExpired;
        bgColor =ColorManager.redNotification;
        break;
      case 'subscription_cancelled':
        type = NotificationType.subscriptionCancelled;
        bgColor = ColorManager.redNotification;
        break;
      case 'upcoming_ride':
        type = NotificationType.upcomingRide;
        bgColor = ColorManager.BlueNotification;
        notificationActions = (data['actions'] as List?)?.map((e) => e.toString()).toList();
        break;
      case 'vehicle_on_way':
        type = NotificationType.vehicleOnWay;
        bgColor = ColorManager.BlueNotification;
        break;
      case 'driver_message':
        type = NotificationType.driverMessage;
        bgColor = ColorManager.BlueNotification;
        break;
      case 'arrived_destination':
        type = NotificationType.arrivedDestination;
        bgColor = ColorManager.BlueNotification;
        break;
      default:
        type = NotificationType.unknown;
    }

    return AppNotification(
      type: type,
      title: data['title'] ?? "No Title",
      body: data['body'] ?? "No Body",
      time: data['time'] ?? "Unknown time",
      backgroundColor: bgColor,
      imageAsset: imageAsset, // Pass image asset path
      actions: notificationActions,
      routeName: routeName,
    );
  }
}

class NotificationScreen extends StatefulWidget {
  final RemoteMessage? initialMessage;

  const NotificationScreen({super.key, this.initialMessage});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  StreamSubscription<RemoteMessage>? _onMessageSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

  @override
  void initState() {
    super.initState();
    _initializeFirebaseAndLoadNotifications();
    _setupFirebaseMessaging();
  }

  @override
  void dispose() {
    // Cancel the subscriptions when the widget is disposed
    _onMessageSubscription?.cancel();
    _onMessageOpenedAppSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeFirebaseAndLoadNotifications() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
      );
    }
    await _fetchNotificationsFromFirestore();
    if (widget.initialMessage != null) {
      setState(() {
        _notifications.insert(0, AppNotification.fromFirebaseMessage(widget.initialMessage!));
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _fetchNotificationsFromFirestore() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('notifications')
          .orderBy('timestamp', descending: true)
          .get();

      if (mounted) {
        setState(() {
          _notifications.clear(); // Clear existing simulated data
          _notifications.addAll(querySnapshot.docs
              .map((doc) => AppNotification.fromFirestore(doc.data()))
              .toList());
        });
      }
    } catch (e) {
      print('Error fetching notifications from Firestore: $e');
    }
  }

  void _setupFirebaseMessaging() {
    _onMessageSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      if (message.notification != null || message.data.isNotEmpty) {
        print('Message also contained a notification: ${message.notification}');
        if (mounted) {
          setState(() {
            _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
          });
        }
      }
    });


    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('App opened from terminated state with message: ${message.data}');
        // Only call setState if the widget is still mounted
        if (mounted) {
          setState(() {
            _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
          });
        }
      }
    });

    _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Message opened app from background: ${message.data}');
      // Only call setState if the widget is still mounted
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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(context, Routes.HomeRoute);
          },
        ),
        title: const Text(
          "Notifications",
          style: TextStyle(fontWeight: FontWeight.w600,fontFamily: 'Poppins',fontSize: 25),
        ),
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

class NotificationCard extends StatelessWidget {
  final AppNotification notification;

  const NotificationCard({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (notification.routeName != null) {
          Navigator.of(context).pushNamed(notification.routeName!);
        } else {
          print('No specific route defined for this notification.');
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        color: notification.backgroundColor ?? ColorManager.BlueNotification,
        elevation: 0, // Remove shadow to match the design
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (notification.imageAsset != null)
                    Container(
                      padding: const EdgeInsets.all(4.0), // Smaller padding for image
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50, // Light blue background for image
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval( // Clip the image to a circle
                        child: Image.asset( // Changed to Image.asset
                          notification.imageAsset!,
                          width: 40, // Adjust size as needed
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.broken_image,
                              color: Colors.red,
                              size: 30,
                            );
                          },
                        ),
                      ),
                    )
                  else // Fallback to default icon if no image asset path
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: ColorManager.BlueNotification, // Light blue background for image
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/images/png/historie.png', // Path to your image asset
                        width: 20,  // Same size as your icon was
                        height: 20,
                        color: Colors.blue, // Optional: if you want to tint the image
                      ),
                    ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          notification.body,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    notification.time,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                ],
              ),
              if (notification.actions != null && notification.actions!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end, // Align buttons to the right
                    children: notification.actions!.map((action) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: OutlinedButton(
                          onPressed: () {
                            // Handle button press
                            print('${action} button pressed for ${notification.title}');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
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