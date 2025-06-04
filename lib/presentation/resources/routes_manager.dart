import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/strings_manager.dart';
import '../Authentication/OTP/otp_page.dart';
import '../Authentication/Login/login_page.dart';
import '../Home/Home_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../complaint/complaint.dart';
import '../live_tracking/map.dart';
import '../onBoarding/onBoarding_view.dart';
import '../privateCar/privateCar1/PrivateCar_subscription/private_car.dart';
import '../profile_setup/profile_setup/profile_setup_page.dart';
import '../profile_setup/profile_setup_screen.dart';
import '../profile_setup/welcome_profile/welcome_profile_screen.dart';
import '../settings/settings_page.dart';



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
  static const String WelcomeRoute = '/Welcome';
static const String settingsRoute = '/settings';



}
//LoginPage


class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.OTP:
        return MaterialPageRoute(builder: (_) => OTPPage());
        //////////////////////////////////////////////////////////
      case Routes.loginRoute:
        return MaterialPageRoute(builder: (_) => SignInScreen());           //SignInScreen());
    //////////////////////////////////////////////////////////NavigationBottom
      case Routes.ProfileSetup:
        return MaterialPageRoute(builder: (_) => EditProfilePage());
    //////////////////////////////////////////////////////////
      case Routes.WelcomeRoute:
        return MaterialPageRoute(builder: (_) => WelcomeScreen());
    //////////////////////////////////////////////////////////


      case Routes.notificationRoute:
        final message = settings.arguments as RemoteMessage;
        return MaterialPageRoute(builder: (_) => NotificationScreen(message:message));
    //////////////////////////////////////////////////////////
      case Routes.onBoardingRoute:
        return MaterialPageRoute(builder: (_) =>  OnBoardingView());
    //////////////////////////////////////////////////////////

      case Routes.HomeRoute:
        return MaterialPageRoute(builder: (_) =>  HomeScreen());
    //////////////////////////////////////////////////////////




      case Routes.settingsRoute:
        return MaterialPageRoute(builder: (_) => SettingsScreen());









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