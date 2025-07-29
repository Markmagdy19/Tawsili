import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/live_tracking/map.dart';
import 'package:tawsilii/presentation/resources/strings_manager.dart';
import '../Authentication/OTP/otp_page.dart';
import '../Authentication/Login/login_page.dart';
import '../Authentication/newPassword/reset_password_screen.dart';
import '../FAQS/FAQS.dart';
import '../Historical Data & Reports/filter_screen.dart';
import '../Home/Home_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../School_bus/school-bus-tracking.dart';
import '../School_bus/subscription_code_entry.dart';
import '../Terms-privacy-policy/terms-privacy-policy.dart';

import '../complaint/complaint.dart';
import '../knoweldge-base/knoweldge-base-details-screen.dart';
import '../knoweldge-base/knoweldge_base.dart';
import '../onBoarding/onBoarding_view.dart';
import '../privateCar/Subscription_private_car_package/subscription_details.dart';
import '../privateCar/cancel-private-car-subscription/cancel subscription_screen.dart';
import '../privateCar/cancel-private-car-subscription/cancel_confirmation_screen.dart';
import '../profile_setup/profile_setup/profile_setup_page.dart';
import '../profile_setup/welcome_profile/welcome_profile_screen.dart';
import '../settings/settings_page.dart';
import '../support/support_screen.dart';
import '../university_bus/active_university_bus_subscription/uni-bus-subscription-details.dart';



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
  static const String CancelRoute = '/Cancel';
  static const String CancelRoute2 = '/Cancel2';
  static const String supportRoute = '/support';
  static const String filterRoute = '/filter';
  static const String PrivCardetailsRoute = '/PrivCardetails';
  static const String UniBusdetailsRoute = '/UniBusdetails';
  static const String complaintRoute = '/complaint';
  static const String verifySchoolBusTrackingService  ='/verifySchoolBusTrackingService';
  static const String KnoweledgeBaseRoute = '/KnoweledgeBase';
  static const String KnoweledgeBaseDetailsRoute = '/KnoweledgeBaseDetails';
  static const String TrackRoute = '/Track';
  static const String CustomizedRouteTimeConfirmationRoute = '/CustomizedRouteTimeConfirmation';
  static const String FAQSRoute = '/FAQS';
  static const String FAQSDetailsRoute = '/FAQSDetails';
  static const String SchoolBusTrackRoute = '/SchoolBusTrack';
  static const String PrivacyPolicyRoute = '/PrivacyPolicy';
  static const String  resetPasswordRoute = '/resetPassword';

}


class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.OTP:
        final phoneNumber = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => OTPPage(phoneNumber: phoneNumber));
    //////////////////////////////////////////////////////////
      case Routes.loginRoute:
        return MaterialPageRoute(builder: (_) => SignInScreen ());           //SignInScreen());
    //////////////////////////////////////////////////////////NavigationBottom


      case Routes.resetPasswordRoute:
        return MaterialPageRoute(builder: (_) => ResetPasswordScreen ());           //SignInScreen());
    //////////////////////////////////////////////////////////NavigationBottom




      case Routes.ProfileSetup:
        return MaterialPageRoute(builder: (_) => EditProfilePage());
    //////////////////////////////////////////////////////////






      case Routes.PrivacyPolicyRoute:
        return MaterialPageRoute(builder: (_) => TermsPrivacyPolicyScreen());
    //////////////////////////////////////////////////////////


      case Routes.WelcomeRoute:
        return MaterialPageRoute(builder: (_) => WelcomeScreen());
    //////////////////////////////////////////////////////////


      // case Routes.CancelRoute:
      //   return MaterialPageRoute(builder: (_) => CancellationScreen());
      //
      //


      case Routes.filterRoute:
        return MaterialPageRoute(builder: (_) => FilterScreen());
    ///////////////////////////////////////////////CancellationScreen///////////


      case Routes.supportRoute:
        return MaterialPageRoute(builder: (_) => SupportPage());
    ///////////////////////////////////////////////CancellationScreen///////////


      case Routes.PrivCardetailsRoute:
        return MaterialPageRoute(builder: (_) => PrivateCarSubscriptionDetailsScreen(subscriptioncode:"",));


        ///////////////////////////////////////////////CancellationScreen///////////



      case Routes.UniBusdetailsRoute:
        return MaterialPageRoute(builder: (_) => UniBusSubscriptionDetailsScreen());
    ///////////////////////////////////////////////CancellationScreen///////////




      case Routes.complaintRoute:
        return MaterialPageRoute(builder: (_) => ComplaintSupportScreen());
    ///////////////////////////////////////////////CancellationScreen///////////




      case Routes.TrackRoute:
        return MaterialPageRoute(builder: (_) => MapSscreen());
    ///////////////////////////////////////////////CancellationScreen///////////




      case Routes.SchoolBusTrackRoute:
        return MaterialPageRoute(builder: (_) => SchoolBusTracking());
    ///////////////////////////////////////////////CancellationScreen///////////

    //
    //   case Routes.KnoweledgeBaseDetailsRoute:
    //     return MaterialPageRoute(builder: (_) => KnowledgeBaseDetailsScreen());
    // ///////////////////////////////////////////////CancellationScreen///////////



    //   case Routes.FAQSDetailsRoute:
    //     return MaterialPageRoute(builder: (_) => FAQDetailsScreen(faqId: someValidFaqId,));
    // ///////////////////////////////////////////////CancellationScreen///////////



      case Routes.KnoweledgeBaseRoute:
        return MaterialPageRoute(builder: (_) => KnowledgeBaseScreen());
    ///////////////////////////////////////////////CancellationScreen///////////////

      case Routes.FAQSRoute:
        return MaterialPageRoute(builder: (_) => FAQSScreen());
    ///////////////////////////////////////////////CancellationScreen///////////




      // case Routes.CancelRoute2:
      //   return MaterialPageRoute(builder: (_) => CancellationSuccessScreen());


      case Routes.verifySchoolBusTrackingService:
        return MaterialPageRoute(builder: (_) => SubscriptionCodeScreen());
    ///////////////////////////////////////////////CancellationScreen///////////






      case Routes.notificationRoute:
        return MaterialPageRoute(builder: (_) => NotificationScreen());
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