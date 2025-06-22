import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart'; // Ensure this import is correct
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

  // Custom widget to represent a menu item as seen in the design
  Widget _buildMenuItem({
    required String iconPath,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor, // Optional color for the icon
    double iconWidth = 22,
    double iconHeight = 22,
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
                style: const TextStyle(fontSize: 16, color: Colors.black),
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

    return Scaffold(
      backgroundColor: Colors.transparent, // Changed to transparent
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // Main content card - Removed outer Padding
                  Padding(
                    // Added a consistent top padding for the first card
                    padding: const EdgeInsets.only(top: 40.0),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20.0),
                      // Use margin for spacing from sides
                      decoration: BoxDecoration(
                        color: Colors.white,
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
                        children: [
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
                                                (
                                                  err,
                                                  stack,
                                                ) => const CircleAvatar(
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
                                                      // Use a Column to arrange multiple widgets vertically
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      // Optional: Align text to the start
                                                      children: [
                                                        Text(
                                                          user.first_name ??
                                                              'User Name',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 24,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        // Now correctly inside the Column's children
                                                        Text(
                                                          user.email ??
                                                              'No Email Provided',
                                                          // Handle null email
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        // Now correctly inside the Column's children
                                                        Text(
                                                          user.phoneNumber ??
                                                              'No Phone Number Provided',
                                                          // Handle null phoneNumber
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                loading:
                                                    () => const Text(
                                                      'Loading...',
                                                      style: TextStyle(
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                error:
                                                    (err, stack) => const Text(
                                                      'User Name',
                                                      // Consider a more informative error message here
                                                      style: TextStyle(
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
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
                            // Added a loading indicator for the entire profile section
                            error: (err, stack) => Text('Error: $err'),
                          ),
                          _buildMenuItem(
                            iconPath: 'assets/images/png/edit-01.png',

                            title: 'edit_personal_info',
                            onTap: () {
                              Navigator.pushReplacementNamed(
                                context,
                                Routes.ProfileSetup,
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

                          _buildMenuItem(
                            iconPath: 'assets/images/png/notification.png',
                            iconColor: ColorManager.black,

                            title: 'notifications',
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

                          _buildMenuItem(
                            iconPath: 'assets/images/png/gearshape.png',
                            title: 'support',
                            onTap: () {
                              Navigator.pushNamed(context, Routes.supportRoute);
                            },
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                          ),

                          _buildMenuItem(
                            iconPath: 'assets/images/png/cash.png',
                            title: 'manage_payment_method',
                            // You'll need to add this key to your localization files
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
                            title: 'terms_and_privacy_policy',
                            // You'll need to add this key to your localization files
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
                            title: 'FAQS',
                            // You'll need to add this key to your localization files
                            onTap: () {
                              // TODO: Implement navigation to FAQs screen
                            },
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                          ),

                          _buildMenuItem(
                            iconPath:
                                'assets/images/png/list.bullet.below.rectangle.png',
                            title: 'knowledge_base',
                            onTap: () {
                              // TODO: Implement navigation to Knowledge Base screen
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

                          Padding(
                            // Keep padding for language section title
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
                                controlAffinity:
                                    ListTileControlAffinity.trailing,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                ), // Adjust padding
                              ),
                              RadioListTile<String>(
                                title: Text(
                                  'arabic'.tr(),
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
                                controlAffinity:
                                    ListTileControlAffinity.trailing,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                ), // Adjust padding
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Verify School Bus Tracking Service - Removed outer Padding, using margin
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20.0),
                    // Use margin for consistent spacing
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 15.0,
                      horizontal: 20.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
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
                    child: InkWell(
                      // InkWell inside Container to make it tappable
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Routes.verifySchoolBusTrackingService,
                        );
                      },
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/png/Vector.png', // Assume asset path
                            width: 22,
                            height: 22,
                            color:
                                Colors
                                    .redAccent, // Red color for this icon as in design
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              'verify_school_bus_tracking_service'.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.redAccent,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Spacing before Log Out button
                  // Log Out Button - Removed outer Padding, using margin
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20.0),
                    // Use margin for consistent spacing
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 15.0,
                      horizontal: 20.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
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
                    child: InkWell(
                      // InkWell inside Container to make it tappable
                      onTap: () async {
                        Dialogs.showProgressBar(context); // Show a progress bar
                        try {
                          await ref.read(authServiceProvider).signOut();
                          if (context.mounted) {
                            Navigator.pop(context); // Dismiss the progress bar
                            // Navigate to the login screen and remove all previous routes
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
                            Navigator.pop(context); // Dismiss the progress bar
                            Dialogs.showSnackbar(
                              context,
                              'Failed to sign out: $e',
                            );
                          }
                        }
                      },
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
                            'log_out'.tr(), // Add this key to localization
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
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
