import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:tawsilii/presentation/Notifications/Api-service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../Authentication/Login/auth_service-login.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart'; // Make sure this is imported
import '../../domain/models/Notification/model.dart';

// Define the NotificationApiService provider here or in a central providers.dart file
// This is crucial for fixing the error.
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
  public, // Added for the new notification type
}

class AppNotification {
  final NotificationType type;
  final String title;
  final String body;
  final String time;
  final Color? backgroundColor;
  final String? imageAsset;
  final List<String>? actions;
  final String? routeName;
  final NotificationDetailData? nData; // Added to pass nData down for text color

  AppNotification({
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.backgroundColor,
    this.imageAsset,
    this.actions,
    this.routeName,
    this.nData, // Initialize nData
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
      nData: null, // Firebase messages don't have nData in this structure
    );
  }

  factory AppNotification.fromApiModel(AppNotificationApiModel apiModel) {
    NotificationType type = NotificationType.unknown;
    List<String>? notificationActions;

    print('Processing API Model: Title="${apiModel.title}", Type="${apiModel.nType}", CreatedAt="${apiModel.nData.createdAt}"');

    switch (apiModel.nType) {
      case 'subscription':
        if (apiModel.title.contains("subscribed")) {
          type = NotificationType.subscribed;
        } else if (apiModel.title.contains("Cancelled")) {
          type = NotificationType.subscriptionCancelled;
        } else {
          type = NotificationType.unknown;
        }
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
      case 'public': // Handle the new 'public' type
        type = NotificationType.public;
        break;
      default:
        type = NotificationType.unknown;
    }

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
        return timeString;
      }
    }

    final formattedTime = _formatTime(apiModel.nData.createdAt);
    print('Mapped AppNotification: Title="${apiModel.title}", Body="${apiModel.body}", Time="$formattedTime", BGColor=${apiModel.nData.backgroundColorHex}, Icon="${apiModel.nData.icon}"');

    return AppNotification(
      type: type,
      title: apiModel.title,
      body: apiModel.body,
      time: formattedTime,
      backgroundColor: apiModel.nData.backgroundColor, // Use the Color getter
      imageAsset: apiModel.nData.icon.isNotEmpty ? apiModel.nData.icon : null,
      actions: notificationActions,
      routeName: null,
      nData: apiModel.nData, // Pass the nData object
    );
  }

  factory AppNotification.fromFirestore(Map<String, dynamic> data) {
    return AppNotification(
      type: NotificationType.unknown,
      title: data['title'] ?? 'Firestore Title',
      body: data['body'] ?? 'Firestore Body',
      time: data['timestamp']?.toDate() != null ? DateTime.now().difference(data['timestamp'].toDate()).inHours.toString() + 'h ago' : 'N/A',
    );
  }
}

// Changed to ConsumerStatefulWidget
class NotificationScreen extends ConsumerStatefulWidget {
  final RemoteMessage? initialMessage;

  const NotificationScreen({super.key, this.initialMessage});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState(); // Changed return type
}

// Changed to ConsumerState
class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;
  late NotificationApiService _apiService; // Declare as late, initialized in initState
  int _currentPage = 1;

  StreamSubscription<RemoteMessage>? _onMessageSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

  @override
  void initState() {
    super.initState();
    _apiService = ref.read(notificationApiServiceProvider); // Get the service instance from Riverpod
    _initializeFirebaseAndLoadNotifications();
    _setupFirebaseMessaging();
  }

  @override
  void dispose() {
    _onMessageSubscription?.cancel();
    _onMessageOpenedAppSubscription?.cancel();
    super.dispose();
  }

  Future<String?> _getClientToken() async {
    // This method is now effectively redundant since _apiService gets its token via AuthService.
    // However, if you still have logic here that *directly* needs the token, you can use:
    // final authService = ref.read(authServiceProvider);
    // return authService.getToken();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('client_token'); // Assuming you save it under 'client_token'
  }

  Future<void> _initializeFirebaseAndLoadNotifications() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }

    // The _apiService already handles getting the token internally via AuthService
    // when it's initialized through the provider.
    // So, the explicit _apiService.setClientToken(token) might not be strictly necessary
    // for every API call if _initializeDio() is called on construction and token changes.
    // However, keeping it doesn't hurt and adds a layer of certainty if token can change mid-session.

    // 1. Fetch the client token (This part is less critical now as _apiService handles it internally)
    final String? token = await _getClientToken(); // You could remove this if _apiService always fetches its own
    if (token != null) {
      _apiService.setClientToken(token); // Set the token in the API service
      print('Client token successfully set in API service.');
    } else {
      print('Warning: Client token not found. API calls requiring authentication may fail.');
      // You might want to navigate to a login screen or show an error
      // if the token is critical for this screen to function.
    }

    // 2. Now attempt to fetch notifications from the API
    await _fetchNotificationsFromApi();

    if (widget.initialMessage != null) {
      setState(() {
        _notifications.insert(0, AppNotification.fromFirebaseMessage(widget.initialMessage!));
      });
    }
    setState(() {
      _isLoading = false;
    });
    print('Initialization complete. Total notifications: ${_notifications.length}');
  }

  Future<void> _fetchNotificationsFromApi() async {
    print('Attempting to fetch notifications from API...');
    try {
      // Pass the current page number
      final apiResponse = await _apiService.getNotifications(page: _currentPage);
      print('API Response status: ${apiResponse.status}, message: ${apiResponse.message}');

      if (mounted) {
        setState(() {
          _notifications.clear();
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
      if (mounted) {
        setState(() {
          _isLoading = false;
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
    // Determine text color based on nData's textColor, or default to black87
    final Color? cardTextColor = notification.nData?.textColor;

    return InkWell(
      onTap: () {
        // Existing routeName logic takes precedence
        if (notification.routeName != null && notification.routeName!.isNotEmpty) {
          Navigator.of(context).pushNamed(notification.routeName!);
        } else {
          // New switch case for navigation based on notification type
          switch (notification.type) {
            case NotificationType.subscribed:
            case NotificationType.subscriptionExpired:
            case NotificationType.subscriptionCancelled:
            // Navigate to a subscription details screen, passing the notification data
              Navigator.of(context).pushNamed(Routes.PrivCardetailsRoute, arguments: notification);
              break;
            case NotificationType.upcomingRide:
            case NotificationType.vehicleOnWay:
            case NotificationType.arrivedDestination:

              Navigator.of(context).pushNamed(Routes.RideDetailsprivRoute, arguments: notification);
              break;
            case NotificationType.driverMessage:

              Navigator.of(context).pushNamed(Routes.chatDriverRoute, arguments: notification);
              break;
            case NotificationType.public:

              Navigator.of(context).pushNamed(Routes.HomeRoute, arguments: notification);
              break;
            case NotificationType.unknown:
            default:
              print('No specific navigation defined for this notification type: ${notification.type}');
              // Optionally, you can navigate to a generic notification detail screen
              // or show a dialog/snackbar for unknown types.
              // Example: Navigator.of(context).pushNamed(Routes.GenericNotificationDetailsRoute, arguments: notification);
              break;
          }
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        color: notification.backgroundColor ?? ColorManager.BlueNotification,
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
                  if (notification.imageAsset != null && notification.imageAsset!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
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
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: ColorManager.BlueNotification,
                        shape: BoxShape.circle,
                      ),
                      // child: Image.asset(
                      //   'assets/images/png/historie.png',
                      //   width: 20,
                      //   height: 20,
                      //   color: Colors.blue,
                      // ),
                    ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: cardTextColor ?? Colors.black87, // Apply dynamic text color
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          notification.body,
                          style: TextStyle(
                            fontSize: 14,
                            color: cardTextColor?.withOpacity(0.8) ?? Colors.grey.shade600, // Apply dynamic text color
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    notification.time,
                    style: TextStyle(
                      fontSize: 12,
                      color: cardTextColor?.withOpacity(0.7) ?? Colors.grey.shade500, // Apply dynamic text color
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: cardTextColor?.withOpacity(0.6) ?? Colors.grey.shade400, // Apply dynamic text color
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
                            foregroundColor: cardTextColor ?? Colors.blue, // Apply dynamic text color
                            side: BorderSide(color: cardTextColor ?? Colors.blue), // Apply dynamic text color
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