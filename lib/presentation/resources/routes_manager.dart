import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/strings_manager.dart';

import '../Authentication/Login/login_page.dart';
import '../Authentication/loginn/create_account.dart';
import '../Authentication/loginn/login_screen.dart';
import '../Authentication/otp.dart';
import '../Home/Home_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../onBoarding/onBoarding_view.dart';
import '../profile_setup/profile_setup_screen.dart';



class Routes {
  static const String loginRoute = "/login";
  static const String notificationRoute = "/notification";
  static const String registerRoute = "/register";
  static const String forgotPasswordRoute = "/forgotPassword";
  static const String onBoardingRoute = "/onBoarding";
  static const String mainRoute = "/main";
  static const String OTP = "/OTP";
  static const String ProfileSetup = "/ProfileSetup";
  static const String HomeRoute = '/Home';



}
//LoginPage


class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.OTP:
        return MaterialPageRoute(builder: (_) => OTPScreen());
        //////////////////////////////////////////////////////////
      case Routes.loginRoute:
        return MaterialPageRoute(builder: (_) => LoginScreen());
    //////////////////////////////////////////////////////////
      case Routes.ProfileSetup:
        return MaterialPageRoute(builder: (_) => ProfileSetupScreen());
    //////////////////////////////////////////////////////////


      case Routes.notificationRoute:
        final message = settings.arguments as RemoteMessage;
        return MaterialPageRoute(builder: (_) => NotificationScreen(message:message));
    //////////////////////////////////////////////////////////
      case Routes.onBoardingRoute:
        return MaterialPageRoute(builder: (_) => const OnBoardingView());
    //////////////////////////////////////////////////////////

      case Routes.HomeRoute:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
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