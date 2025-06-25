// welcome_profile_screen.dart
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart';

import '../../resources/color_manager.dart';
import '../../resources/language/language_manager.dart';
import '../../resources/language/language_notifier.dart';
import '../../resources/routes_manager.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _notificationsEnabled = true;
  late String _selectedLanguage; // Stores 'English' or 'العربية' for UI radio button selection
  File? _profileImage;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _selectedLanguage = ''; // Initialize to empty string, didChangeDependencies will set it
    print('DEBUG: [WelcomeScreen] initState called.'); // Debug print
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentLocaleCode = context.locale.languageCode;
    print('DEBUG: [WelcomeScreen] didChangeDependencies: context.locale.languageCode is: ${currentLocaleCode}'); // Debug print

    // Map the language code ('en' or 'ar') to the display string ('English' or 'العربية')
    final newSelectedLanguage =
    (currentLocaleCode == ENGLISH_CODE) // Use constants from language_manager.dart
        ? 'English'
        : 'العربية';

    if (_selectedLanguage != newSelectedLanguage) {
      setState(() {
        _selectedLanguage = newSelectedLanguage;
        print('DEBUG: [WelcomeScreen] _selectedLanguage updated to $_selectedLanguage for UI.'); // Debug print
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: [WelcomeScreen] build called. Current _selectedLanguage for UI: $_selectedLanguage'); // Debug print
    final localeNotifier = ref.read(localeProvider.notifier);
    final userProfileAsyncValue = ref.watch(userProfileProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            userProfileAsyncValue.when(
              data: (user) => Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(45.0),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 28,
                            color: ColorManager.blue,
                            fontFamily: 'Poppins',
                          ),
                          children: [
                            TextSpan(
                              text: 'Welcome, '.tr(), // Use .tr() if this is meant to be translated too
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: user.first_name ?? 'there'.tr(), // Use .tr()
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 0.0),
                      child: Text(
                        'finishing_profile'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: ColorManager.darkGray),
                      ),
                    ),
                    SizedBox(height: 30),
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: ColorManager.profile,
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!)
                              : const AssetImage('assets/default_profile.png')
                          as ImageProvider,
                        ),
                        Positioned(
                          bottom: -2,
                          right: -4,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: ColorManager.profile,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white),
                              ),
                              child: Icon(
                                Icons.camera_alt_outlined,
                                color: ColorManager.black,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      user.first_name ?? 'no_name_provided'.tr(), // Use .tr() for default text
                      style:  TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: ColorManager.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      user.email ?? 'no_email_provided'.tr(), // Use .tr() for default text
                      style: TextStyle(fontSize: 14, color: ColorManager.darkGray),
                    ),
                    SizedBox(height: 4),
                    Text(
                      user.phoneNumber ?? 'no_phone_number_provided'.tr(), // Use .tr() for default text
                      style: TextStyle(fontSize: 14, color: ColorManager.darkGray),
                    ),
                  ],
                ),
              ),
              loading: () => Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error loading profile: ${err}')),
            ),

            Padding(
              padding: const EdgeInsets.only(
                left: 42.0,
                right: 30.0,
              ),
              child: ListTile(
                leading: Image.asset(
                  'assets/images/png/edit-01.png',
                  width: 22,
                  height: 22,
                  color: ColorManager.black,
                ),
                title: Text('edit_personal_info'.tr(),
                ),

                onTap: () {
                  Navigator.pushReplacementNamed(context, Routes.ProfileSetup);
                },
              ),
            ),

            const Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
            ),

            Padding(
              padding: const EdgeInsets.only(
                left: 42.0,
                right: 30.0,
              ),
              child: ListTile(
                leading: Image.asset(
                  'assets/images/png/notification.png',
                  width: 17,
                  height: 22,
                  color: ColorManager.black,
                ),
                title: Text('notifications'.tr()),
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
            ),

            const Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
            ),

            Padding(
              padding: const EdgeInsets.only(
                left: 42.0,
                right: 30.0,
              ),
              child: ListTile(
                leading: Image.asset(
                  'assets/images/png/language.png',
                  width: 24,
                  height: 24,
                  color: ColorManager.black,
                ),
                title: Text('language'.tr()),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(
                left: 42.0,
                right: 30.0,
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: Text(
                      'english'.tr(),
                      style: TextStyle(
                        color: _selectedLanguage == 'English'
                            ? ColorManager.blue
                            : Colors.black,
                      ),
                    ),
                    value: 'English',
                    groupValue: _selectedLanguage,
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() {
                          _selectedLanguage = value;
                          print('DEBUG: [WelcomeScreen] English radio selected. Calling setLocale with ENGLISH_LOCAL.'); // Debug print
                          localeNotifier.setLocale(context, ENGLISH_LOCAL); // Use constant
                        });
                      }
                    },
                    activeColor: ColorManager.blue,
                    fillColor: MaterialStateProperty.all(ColorManager.blue),
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                  RadioListTile<String>(
                    title: Text(
                      'العربية'.tr(),
                      style: TextStyle(
                        color: _selectedLanguage == 'العربية'
                            ? ColorManager.blue
                            : Colors.black,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    value: 'العربية',
                    groupValue: _selectedLanguage,
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() {
                          _selectedLanguage = value;
                          print('DEBUG: [WelcomeScreen] Arabic radio selected. Calling setLocale with ARABIC_LOCAL.'); // Debug print
                          localeNotifier.setLocale(context, ARABIC_LOCAL); // Use constant
                        });
                      }
                    },
                    activeColor: ColorManager.blue,
                    fillColor: MaterialStateProperty.all(ColorManager.blue),
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                ],
              ),
            ),

            const Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, Routes.HomeRoute);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: ColorManager.blue,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'save_proceed'.tr(),
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, Routes.HomeRoute);
                        },
                        child: Text(
                          'skip_this_step'.tr(),
                          style: const TextStyle(
                            color: ColorManager.darkGray,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}