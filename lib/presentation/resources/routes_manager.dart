import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/strings_manager.dart';
import '../../app/splash_screen.dart';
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
import '../chat/chat_driver/chat_driver_screen.dart';
import '../complaint/complaint.dart';
import '../complaint/support/support_screen.dart';
import '../knoweldge-base/knoweldge_base.dart';
import '../live_tracking/live-tracking-page-uni-bus.dart';
import '../live_tracking/live_tracking_page-priv-car.dart';
import '../onBoarding/onBoarding_view.dart';
import '../privateCar/PrivateCar_subscription/private_car.dart';
import '../privateCar/Subscription_private_car_package/subscription_details.dart';
import '../privateCar/ride-details-screen/ride-details-screen.dart';
import '../profile_setup/manage-active-sessions.dart';
import '../profile_setup/profile_setup/profile_setup_page.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import '../profile_setup/welcome_profile/welcome_profile_screen.dart';
import '../settings/settings_page.dart';
import '../university_bus/active_university_bus_subscription/uni-bus-subscription-details.dart';
import '../university_bus/university_bus_subscription_screen.dart';



class Routes {
  static const String loginRoute = "/login";
  static const String notificationRoute = "/notification";
  static const String registerRoute = "/register";
  static const String forgotPasswordRoute = "/forgotPassword";
  static const String onBoardingRoute = "/onBoarding";
  static const String splashRoute = "/splash";

  static const String OTP = "/OTP";
  static const String ProfileSetup = "/ProfileSetup";
  static const String HomeRoute = '/Home';
  static const String profileSideMenuRoute = '/profileSideMenu';
  static const String WelcomeRoute = '/Welcome';
  static const String settingsRoute = '/settings';
  static const String CancelRoute = '/Cancel';
  static const String CancelRoute2 = '/Cancel2';
  static const String supportRoute = '/support';
  static const String filterRoute = '/filter';
  static const String PrivCardetailsRoute = '/PrivCardetails';
  // static const String UniBusdetailsRoute = '/UniBusdetails';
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
  static const String   chatDriverRoute = '/Driverchat';
  static const String   AddPrivCarRoute = '/addprivCar';
  static const String RideDetailsprivRoute = '/rideDetailpriv';
  static const String TrackRouteUniBus = 'trackUniBus';
  static const String   AddUniBusRoute = '/addunibus';

  static const String ActiveSessionsRoute = '/ActiveSession';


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



      case Routes.splashRoute:
        return MaterialPageRoute(builder: (_) => SplashScreen());
    //////////////////////////////////////////////////////////



      case Routes.ActiveSessionsRoute:
        return MaterialPageRoute(builder: (_) => ManageSessionsScreen());
    //////////////////////////////////////////////////////////




      case Routes.AddPrivCarRoute:
        return MaterialPageRoute(builder: (_) => PrivateCarServiceScreen());
    //////////////////////////////////////////////////////////


      case Routes.TrackRouteUniBus:
        return MaterialPageRoute(builder: (_) => LiveTrackingPageUniBus());
    //////////////////////////////////////////////////////////



      case Routes.AddUniBusRoute:
        return MaterialPageRoute(builder: (_) => UniversityBusServiceScreen());
    //////////////////////////////////////////////////////////





      case Routes.profileSideMenuRoute:
        return MaterialPageRoute(builder: (_) => ProfileSideMenu());
    //////////////////////////////////////////////////////////





    //////////////////////////////////




      case Routes.PrivacyPolicyRoute:
        return MaterialPageRoute(builder: (_) => TermsPrivacyPolicyScreen());
    //////////////////////////////////////////////////////////


      case Routes.WelcomeRoute:
        return MaterialPageRoute(builder: (_) => WelcomeScreen());
    //////////////////////////////////////////////////////////





      case Routes.filterRoute:
        return MaterialPageRoute(builder: (_) => FilterScreen());
    ///////////////////////////////////////////////CancellationScreen///////////


      case Routes.supportRoute:
        return MaterialPageRoute(builder: (_) => SupportPage());
    ///////////////////////////////////////////////CancellationScreen///////////


      case Routes.PrivCardetailsRoute:
        return MaterialPageRoute(builder: (_) => PrivateCarSubscriptionDetailsScreen(subscriptioncode:"", subscriptionID: '',));


        ///////////////////////////////////////////////CancellationScreen///////////



    //   case Routes.UniBusdetailsRoute:
    //     return MaterialPageRoute(builder: (_) => UniBusSubscriptionDetailsScreen());
    // ///////////////////////////////////////////////CancellationScreen///////////
    //



      case Routes.complaintRoute:
        return MaterialPageRoute(builder: (_) => ComplaintSupportScreen());
    ///////////////////////////////////////////////CancellationScreen///////////




      case Routes.TrackRoute:
        return MaterialPageRoute(builder: (_) => LiveTrackingPage());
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



      case Routes.chatDriverRoute:
        return MaterialPageRoute(builder: (_) => ChatDriverScreen());
    ///////////////////////////////////////////////CancellationScreen///////////

      case Routes.RideDetailsprivRoute:
        return MaterialPageRoute(builder: (_) => PrivRideDetailsScreen());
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
    ////////////////////////////RideDetailsScreen////////HomeScreen//////////////////////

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