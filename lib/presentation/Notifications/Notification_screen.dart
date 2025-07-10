import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:tawsilii/presentation/Notifications/Api-service.dart';

import '../resources/color_manager.dart'; // Ensure this path is correct for your color definitions
import '../resources/routes_manager.dart'; // Ensure this path is correct for your routes
import '../../domain/models/Notification/model.dart'; // Import your API models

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
  final String time;
  final Color? backgroundColor;
  final String? imageAsset; // Expecting a local asset path, or null/empty
  final List<String>? actions;
  final String? routeName;

  AppNotification({
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.backgroundColor,
    this.imageAsset,
    this.actions,
    this.routeName,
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
        return "${time.day}/${time.month}/${time.year}";
      }
    }

    return AppNotification(
      type: type,
      title: message.notification?.title ?? "No Title",
      body: message.notification?.body ?? "No Body",
      time: _formatTime(message.sentTime ?? DateTime.now()),
      backgroundColor: bgColor,
      imageAsset: imageAsset,
      actions: notificationActions,
      routeName: routeName,
    );
  }

  // Factory constructor to create AppNotification from your API model
  factory AppNotification.fromApiModel(AppNotificationApiModel apiModel) {
    NotificationType type = NotificationType.unknown;
    List<String>? notificationActions;

    // Print API model data for debugging
    print('Processing API Model: Title="${apiModel.title}", Type="${apiModel.nType}", CreatedAt="${apiModel.nData.createdAt}"');

    switch (apiModel.nType) {
      case 'subscription': // Covers subscribed and subscription_cancelled based on title
        if (apiModel.title.contains("subscribed")) {
          type = NotificationType.subscribed;
        } else if (apiModel.title.contains("Cancelled")) {
          type = NotificationType.subscriptionCancelled;
        } else {
          type = NotificationType.unknown;
        }
        break;
      case 'message': // Corresponds to driver_message
        type = NotificationType.driverMessage;
        break;
      case 'active_ride': // Corresponds to vehicle_on_way
        type = NotificationType.vehicleOnWay;
        break;
      case 'upcoming_ride':
        type = NotificationType.upcomingRide;
        notificationActions = ['Reschedule', 'Cancel']; // Assuming these actions from your previous logic
        break;
      case 'ride': // Corresponds to arrived_destination
        type = NotificationType.arrivedDestination;
        break;
      default:
        type = NotificationType.unknown;
    }

    // Helper function to format time (same as before)
    String _formatTime(String timeString) {
      try {
        final dateTime = DateTime.parse(timeString);
        final now = DateTime.now();
        final difference = now.difference(dateTime);

        if (difference.inMinutes < 1) {
          return "Just now";
        } else if (difference.inHours < 1) {
          return "${difference.inMinutes}m ago";
        } else if (difference.inDays < 1) {
          return "${difference.inHours}h ago";
        } else if (difference.inDays < 7) {
          return "${difference.inDays}d ago";
        } else {
          return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
        }
      } catch (e) {
        print('Error parsing time "$timeString": $e');
        return timeString; // Return original string if parsing fails
      }
    }

    final formattedTime = _formatTime(apiModel.nData.createdAt);
    print('Mapped AppNotification: Title="${apiModel.title}", Body="${apiModel.body}", Time="$formattedTime", BGColor=${apiModel.nData.backgroundColor}, Icon="${apiModel.nData.icon}"');

    return AppNotification(
      type: type,
      title: apiModel.title,
      body: apiModel.body,
      time: formattedTime,
      backgroundColor: apiModel.nData.backgroundColor,
      imageAsset: apiModel.nData.icon.isNotEmpty ? apiModel.nData.icon : null, // Use icon if available, otherwise null
      actions: notificationActions,
      routeName: null, // Assuming API doesn't provide routeName directly for AppNotification
    );
  }

  // Placeholder for fromFirestore, keep if you need Firestore integration
  factory AppNotification.fromFirestore(Map<String, dynamic> data) {
    // Implement your Firestore mapping logic here
    return AppNotification(
      type: NotificationType.unknown, // Or map to a specific type
      title: data['title'] ?? 'Firestore Title',
      body: data['body'] ?? 'Firestore Body',
      time: data['timestamp']?.toDate() != null ? DateTime.now().difference(data['timestamp'].toDate()).inHours.toString() + 'h ago' : 'N/A',
      // Map other fields from Firestore data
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
  final NotificationApiService _apiService = NotificationApiService(); // Instantiate your API service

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
    _onMessageSubscription?.cancel();
    _onMessageOpenedAppSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeFirebaseAndLoadNotifications() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    await _fetchNotificationsFromApi(); // Fetch from your API first
    // If you still need Firestore data alongside API data, uncomment and implement _fetchNotificationsFromFirestore()
    // await _fetchNotificationsFromFirestore();

    if (widget.initialMessage != null) {
      setState(() {
        _notifications.insert(0, AppNotification.fromFirebaseMessage(widget.initialMessage!));
      });
    }
    setState(() {
      _isLoading = false; // Set loading to false once data fetch is complete
    });
    print('Initialization complete. Total notifications: ${_notifications.length}');
  }

  Future<void> _fetchNotificationsFromApi() async {
    print('Attempting to fetch notifications from API...');
    try {
      final apiResponse = await _apiService.getNotifications();
      print('API Response status: ${apiResponse.status}, message: ${apiResponse.message}');

      if (mounted) {
        setState(() {
          _notifications.clear(); // Clear existing notifications
          if (apiResponse.status && apiResponse.data.notifications.isNotEmpty) {
            _notifications.addAll(apiResponse.data.notifications
                .map((apiModel) => AppNotification.fromApiModel(apiModel))
                .toList());
            print('Notifications loaded from API: ${_notifications.length} items.');
          } else {
            print('API returned no notifications or status is false.');
          }
        });
      }
    } catch (e) {
      print('Error fetching notifications from API: $e');
      // Optionally, show a snackbar or an error message to the user
      if (mounted) {
        setState(() {
          _isLoading = false; // Stop loading if error occurs
        });
      }
    }
  }



  void _setupFirebaseMessaging() {
    _onMessageSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a Firebase message whilst in the foreground!');
      print('Firebase Message data: ${message.data}');

      if (message.notification != null || message.data.isNotEmpty) {
        print('Firebase Message also contained a notification: ${message.notification}');
        if (mounted) {
          setState(() {
            _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
          });
        }
      }
    });

    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('App opened from terminated state with Firebase message: ${message.data}');
        if (mounted) {
          setState(() {
            _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
          });
        }
      }
    });

    _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Firebase message opened app from background: ${message.data}');
      if (mounted) {
        setState(() {
          _notifications.insert(0, AppNotification.fromFirebaseMessage(message));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    print('Building NotificationScreen. _isLoading: $_isLoading, Notifications count: ${_notifications.length}');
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
          style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins', fontSize: 25),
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
          print('Rendering NotificationCard for: ${notification.title}');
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
    print('Building NotificationCard for title: ${notification.title}, body: ${notification.body}');
    return InkWell(
      onTap: () {
        if (notification.routeName != null) {
          // Existing navigation based on routeName (from Firebase message)
          Navigator.of(context).pushNamed(notification.routeName!);
        } else {
          // New switch case for navigation based on NotificationType
          switch (notification.type) {
            case NotificationType.subscribed:
            // Example: Navigate to a subscription details screen
            //   Navigator.of(context).pushNamed(Routes.subscriptionDetailsRoute);
              break;
            case NotificationType.subscriptionExpired:
            case NotificationType.subscriptionCancelled:
            // Example: Navigate to a screen to manage subscriptions or re-subscribe
            //   Navigator.of(context).pushNamed(Routes.manageSubscriptionRoute);
              break;
            case NotificationType.upcomingRide:
            // Example: Navigate to the upcoming rides section
            //   Navigator.of(context).pushNamed(Routes.upcomingRidesRoute);
              break;
            case NotificationType.vehicleOnWay:
            // Example: Navigate to a live tracking screen for the current ride
            //   Navigator.of(context).pushNamed(Routes.liveTrackingRoute);
              break;
            case NotificationType.driverMessage:
            // Example: Navigate to a chat screen or messages section
            //   Navigator.of(context).pushNamed(Routes.messagesRoute);
              break;
            case NotificationType.arrivedDestination:
            // Example: Navigate to ride history or rating screen
            //   Navigator.of(context).pushNamed(Routes.rideHistoryRoute);
              break;
            case NotificationType.unknown:
            default:
              print('No specific navigation defined for this notification type: ${notification.type}');
              // Optionally, show a generic notification detail screen or a toast
              break;
          }
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        color: notification.backgroundColor ?? ColorManager.BlueNotification, // Use API color or default
        elevation: 0,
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
                  // Display image based on imageAsset or fallback to default
                  if (notification.imageAsset != null && notification.imageAsset!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50, // Or a suitable background for your icon
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset( // Assuming imageAsset is a local asset path
                          notification.imageAsset!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('Error loading image asset: ${notification.imageAsset}, Error: $error');
                            return const Icon(
                              Icons.broken_image,
                              color: Colors.red,
                              size: 30,
                            );
                          },
                        ),
                      ),
                    )
                  else
                  // Fallback default icon if imageAsset is null or empty
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: ColorManager.BlueNotification, // Default background for icon
                        shape: BoxShape.circle,
                      ),
                      // child: Image.asset(
                      //   'assets/images/png/historie.png', // Default icon asset
                      //   width: 20,
                      //   height: 20,
                      //   color: Colors.blue, // Tint for the default icon
                      // ),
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
                            color: Colors.black87, // Default text color for title
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          notification.body,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600, // Default text color for body
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    notification.time,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500, // Default text color for time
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
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: notification.actions!.map((action) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: OutlinedButton(
                          onPressed: () {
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