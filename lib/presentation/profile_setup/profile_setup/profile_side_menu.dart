import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart';
import '../../../app/utils.dart';
import '../../Authentication/Login/auth_service-login.dart';
import '../../Authentication/Login/login_page.dart';
import '../../resources/color_manager.dart';
import '../../resources/language/language_manager.dart';
import '../../resources/language/language_notifier.dart';
import '../../resources/routes_manager.dart';

class ProfileSideMenu extends ConsumerStatefulWidget {
  const ProfileSideMenu({super.key});

  @override
  _ProfileSideMenuState createState() => _ProfileSideMenuState();
}

class _ProfileSideMenuState extends ConsumerState<ProfileSideMenu> {
  bool _notificationsEnabled = true;
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentLocaleCode = context.locale.languageCode;
    final newSelectedLanguage =
        (currentLocaleCode == LanguageType.ENGLISH.getValue())
            ? 'English'
            : 'العربية';

    if (_selectedLanguage != newSelectedLanguage) {
      setState(() {
        _selectedLanguage = newSelectedLanguage;
      });
    }
  }

  Widget _buildMenuItem({
    required String iconPath,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor, // Optional color for the icon
    double iconWidth = 20,
    double iconHeight = 20,
    TextStyle? textStyle, // Add this parameter
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        // Keep internal padding for menu items
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 20.0),
        child: Row(
          children: [
            Image.asset(
              iconPath,
              width: iconWidth,
              height: iconHeight,
              color: iconColor,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title.tr(),
                style:
                    textStyle ??
                    const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localeNotifier = ref.read(localeProvider.notifier);
    final userProfileAsyncValue = ref.watch(userProfileProvider);

    // Get the bottom safe area padding and a reasonable height for the nav bar
    final double bottomPadding =
        MediaQuery.of(context).padding.bottom + kBottomNavigationBarHeight;

    return Scaffold(
      backgroundColor: ColorManager.semiTransparentWhite,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 40.0,
                  left: 20.0,
                  right: 20.0,
                ),
                // Consistent padding for the whole content
                child: Container(
                  width: double.infinity, // Ensure it takes full width
                  decoration: BoxDecoration(
                    color: ColorManager.semiTransparentWhite,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      // User Profile Section
                      userProfileAsyncValue.when(
                        data:
                            (user) => Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      userProfileAsyncValue.when(
                                        data:
                                            (user) => CircleAvatar(
                                              radius: 30,
                                              backgroundImage:
                                                  user.profilePictureUrl !=
                                                              null &&
                                                          user
                                                              .profilePictureUrl!
                                                              .isNotEmpty
                                                      ? NetworkImage(
                                                        user.profilePictureUrl!,
                                                      )
                                                      : const AssetImage(
                                                            'assets/images/png/profile_pic.png',
                                                          )
                                                          as ImageProvider,
                                            ),
                                        loading:
                                            () => const CircleAvatar(
                                              radius: 30,
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                        error:
                                            (err, stack) => const CircleAvatar(
                                              radius: 30,
                                              backgroundImage: AssetImage(
                                                'assets/images/png/profile_pic.png',
                                              ),
                                            ),
                                      ),
                                      const SizedBox(width: 15.0),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          userProfileAsyncValue.when(
                                            data:
                                                (user) => Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${user.first_name ?? ''} ${user.last_name ?? ''}',
                                                      // Combine first and last name
                                                      style: const TextStyle(
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      user.email ??
                                                          'No Email Provided',
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        color:
                                                            ColorManager
                                                                .darkGray,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      user.phoneNumber ??
                                                          'No Phone Number Provided',
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        color:
                                                            ColorManager
                                                                .darkGray,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                            loading:
                                                () => const Text(
                                                  'Loading...',
                                                  style: TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                            error:
                                                (err, stack) => const Text(
                                                  'User Name',
                                                  style: TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                        loading: () => const CircularProgressIndicator(),
                        error: (err, stack) => Text('Error: $err'),
                      ),

                      // Edit Personal Info
                      _buildMenuItem(
                        iconPath: 'assets/images/png/edit-01.png',
                        title: 'edit_personal_info'.tr(),
                        onTap: () {
                          Navigator.pushReplacementNamed(
                            context,
                            Routes.ProfileSetup,
                          );
                        },
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.black,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontWeight: FontWeight.bold, // This makes it bold
                        ),
                      ),
                      const Divider(
                        indent: 20,
                        endIndent: 20,
                        thickness: 0.5,
                        color: Colors.grey,
                      ),

                      // Notifications
                      _buildMenuItem(
                        iconPath: 'assets/images/png/notification.png',
                        iconColor: ColorManager.black,
                        title: 'Notifications'.tr(),
                        iconWidth: 17,
                        iconHeight: 22,
                        trailing: Switch(
                          value: _notificationsEnabled,
                          onChanged: (bool value) {
                            setState(() {
                              _notificationsEnabled = value;
                            });
                          },
                          activeColor: Colors.white,
                          activeTrackColor: ColorManager.blue,
                        ),
                      ),

                      // Support
                      _buildMenuItem(
                        iconPath: 'assets/images/png/gearshape.png',
                        title: "Support".tr(),
                        onTap: () {
                          Navigator.pushNamed(context, Routes.supportRoute);
                        },
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),

                      // Manage Payment Method
                      _buildMenuItem(
                        iconPath: 'assets/images/png/cash.png',
                        title: 'Manage_Payment_Method'.tr(),
                        onTap: () {
                          // TODO: Implement navigation to Manage Payment Method screen
                        },
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),

                      _buildMenuItem(
                        iconPath: 'assets/images/png/Group 627.png',
                        title: 'Terms_and_Privacy_Policy'.tr(),
                        onTap: () {
                          // TODO: Implement navigation to Terms and Privacy Policy screen
                        },
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),

                      _buildMenuItem(
                        iconPath: 'assets/images/png/help.png',
                        title: 'FAQS'.tr(),
                        onTap: () {
                          Navigator.pushNamed(context, Routes.FAQSRoute);
                        },
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),

                      // Knowledge Base
                      _buildMenuItem(
                        iconPath:
                            'assets/images/png/list.bullet.below.rectangle.png',
                        title: 'knowledge_Base',
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            Routes.KnoweledgeBaseRoute,
                          );
                        },
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),

                      const Divider(
                        indent: 20,
                        endIndent: 20,
                        thickness: 0.5,
                        color: Colors.grey,
                      ),

                      // Language Section Title
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 20.0,
                          right: 20.0,
                          top: 10.0,
                          bottom: 5.0,
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/png/language.png',
                              width: 20,
                              height: 20,
                            ),
                            const SizedBox(width: 15),
                            Text(
                              'language'.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Language Radio Buttons
                      Column(
                        children: [
                          RadioListTile<String>(
                            title: Text(
                              'english'.tr(),
                              style: TextStyle(
                                color:
                                    _selectedLanguage == 'English'
                                        ? ColorManager.blue
                                        : Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            value: 'English',
                            groupValue: _selectedLanguage,
                            onChanged: (String? value) {
                              if (value != null) {
                                setState(() {
                                  _selectedLanguage = value;
                                  localeNotifier.setLocale(
                                    context,
                                    ENGLISH_LOCAL,
                                  );
                                });
                              }
                            },
                            activeColor: ColorManager.blue,
                            fillColor: MaterialStateProperty.all(
                              ColorManager.blue,
                            ),
                            controlAffinity: ListTileControlAffinity.trailing,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                          ),
                          RadioListTile<String>(
                            title: Text(
                              'العربية '.tr(),
                              style: TextStyle(
                                color:
                                    _selectedLanguage == 'العربية'
                                        ? ColorManager.blue
                                        : Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            value: 'العربية',
                            groupValue: _selectedLanguage,
                            onChanged: (String? value) {
                              if (value != null) {
                                setState(() {
                                  _selectedLanguage = value;
                                  localeNotifier.setLocale(
                                    context,
                                    ARABIC_LOCAL,
                                  );
                                });
                              }
                            },
                            activeColor: ColorManager.blue,
                            fillColor: MaterialStateProperty.all(
                              ColorManager.blue,
                            ),
                            controlAffinity: ListTileControlAffinity.trailing,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                          ),
                        ],
                      ),

                      const Divider(
                        height: 23,
                        thickness: 1,
                        indent: 20,
                        endIndent: 20,
                        color: ColorManager.divider,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            Routes.verifySchoolBusTrackingService,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 15.0,
                            horizontal: 20.0,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Image.asset(
                                'assets/images/png/Group 625814.png',
                                width: 30,
                                height: 36,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Subscribed_to_School_Bus_Service?'.tr(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      softWrap:
                                          false, // Prevents text from wrapping to the next line
                                    ),
                                    Text(
                                      'Click_Here'.tr(),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                        decorationColor: Colors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // This Divider here is likely nested incorrectly and causing layout issues.
                              // It was inside the Row of the InkWell for "Subscribed to School Bus Service?".
                              // If it's intended to be a separator for this section, it should be outside this InkWell,
                              // similar to the one above "Language Section Title".
                              // Assuming it was meant to be a separator *after* this section.
                              // Removing it from here.
                              // const Divider(
                              //   height: 23,
                              //   thickness: 1,
                              //   indent: 20,
                              //   endIndent: 20,
                              //   color: ColorManager.divider,
                              // ),
                            ],
                          ),
                        ),
                      ),

                      const Divider(
                        height: 23,
                        thickness: 1,
                        indent: 20,
                        endIndent: 20,
                        color: ColorManager.divider,
                      ),

                      const SizedBox(height: 20),
                      // Spacing before Log Out button

                      // Log Out Button
                      InkWell(
                        onTap: () async {
                          Dialogs.showProgressBar(context);
                          try {
                            await ref.read(authServiceProvider).signOut();
                            if (context.mounted) {
                              Navigator.pop(context);
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => SignInScreen(),
                                ),
                                (Route<dynamic> route) => false,
                              );
                              Dialogs.showSnackbar(
                                context,
                                'Signed out successfully!',
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              Navigator.pop(context);
                              Dialogs.showSnackbar(
                                context,
                                'Failed to sign out: $e',
                              );
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 15.0,
                            horizontal: 20.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset(
                                'assets/images/png/logout.png',
                                width: 22,
                                height: 22,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 15),
                              Text(
                                'Log_Out'.tr(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: bottomPadding),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
