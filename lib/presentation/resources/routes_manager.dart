import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/strings_manager.dart';

import '../Authentication/Login/login_page.dart';
import '../Notifications/Notification_screen.dart';
import '../onBoarding/onBoarding_view.dart';



class Routes {
  static const String loginRoute = "/login";
  static const String notificationRoute = "/notification";
  static const String registerRoute = "/register";
  static const String forgotPasswordRoute = "/forgotPassword";
  static const String onBoardingRoute = "/onBoarding";
  static const String mainRoute = "/main";
  static const String storeDetailsRoute = "/storeDetails";
}




class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.loginRoute:
        return MaterialPageRoute(builder: (_) => LoginPage());
        //////////////////////////////////////////////////////////
      case Routes.notificationRoute:
        final message = settings.arguments as RemoteMessage;
        return MaterialPageRoute(builder: (_) => NotificationScreen(message:message));
    //////////////////////////////////////////////////////////
      case Routes.onBoardingRoute:
        return MaterialPageRoute(builder: (_) => const OnBoardingView());
    //////////////////////////////////////////////////////////



      default:
        return unDefinedRoute();
    }}


  static Route<dynamic> unDefinedRoute() {
    return MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(AppStrings.noRouteFound.tr()),
          ),
          body: Center(child: Text(AppStrings.noRouteFound.tr())),
        ));
  }
}