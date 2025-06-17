import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // Import local notifications
import '../resources/routes_manager.dart';

class FirebaseNotifications {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final GlobalKey<NavigatorState>? navigatorKey;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin(); // Initialize local notifications plugin

  FirebaseNotifications({this.navigatorKey});

  Future<String?> initNotifications() async {
    try {
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      print('User granted permission: ${settings.authorizationStatus}');

      // Initialize local notifications
      const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher'); // Your app icon
      const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );
      await flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) async {
          // Handle notification tap
          if (notificationResponse.payload != null) {
            // You can parse the payload (e.g., a route name) and navigate
            print('notification payload: ${notificationResponse.payload}');
            if (navigatorKey?.currentState != null) {
              // Assuming your payload is a JSON string of the RemoteMessage data
              // You'll need to parse it back to a RemoteMessage or similar
              // For simplicity, let's just push to a generic notification route for now
              navigatorKey!.currentState!.pushNamed(
                Routes.notificationRoute,
                arguments: notificationResponse.payload, // Pass payload directly or parsed
              );
            }
          }
        },
      );


      // Get token
      String? token = await _firebaseMessaging.getToken();
      print("FCM Token: $token");

      // Set up handlers
      await handleBackgroundNotification();

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Got a message whilst in the foreground!');
        print('Message data: ${message.data}');

        if (message.notification != null) {
          print('Message also contained a notification: ${message.notification}');
          // Show local notification
          _showLocalNotification(message);
        }
      });

      return token;
    } catch (e) {
      print('Error initializing notifications: $e');
      return null;
    }
  }

  // Function to display a local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'high_importance_channel', // id
      'High Importance Notifications', // name
      channelDescription: 'This channel is used for important notifications.', // description
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );
    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
    DarwinNotificationDetails();
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      message.notification!.title,
      message.notification!.body,
      platformChannelSpecifics,
      payload: message.data['route'], // You can pass data here to handle on tap
    );
  }

  // Handle Notification when received in background/terminated
  void handleMessage(RemoteMessage? message) {
    if (message == null) return;

    if (navigatorKey?.currentState != null) {
      navigatorKey!.currentState!.pushNamed(
        Routes.notificationRoute,
        arguments: message,
      );
    } else {
      print('Navigator key not available for routing');
    }
  }

  // Handle Notification in case of app is terminated or in background
  Future<void> handleBackgroundNotification() async {
    // For when app is terminated
    RemoteMessage? initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      handleMessage(initialMessage);
    }

    // For when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
  }
}