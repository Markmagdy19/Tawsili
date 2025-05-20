import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../resources/routes_manager.dart';

class FirebaseNotifications {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final GlobalKey<NavigatorState>? navigatorKey;

  // Optional: pass the navigatorKey if needed
  FirebaseNotifications({this.navigatorKey});

  Future<String?> initNotifications() async {
    try {
      // Request permission (works differently on iOS vs Android)
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      print('User granted permission: ${settings.authorizationStatus}');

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
          // You might want to show a local notification here
        }
      });

      return token;
    } catch (e) {
      print('Error initializing notifications: $e');
      return null;
    }
  }

  // Handle Notification when received in background/terminated
  void handleMessage(RemoteMessage? message) {
    if (message == null) return;

    // Use navigatorKey if provided, otherwise try to use the default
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