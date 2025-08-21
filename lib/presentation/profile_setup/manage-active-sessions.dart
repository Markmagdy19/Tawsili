import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../app/constants.dart';
import '../Authentication/Login/auth_service-login.dart';
import '../resources/language/language_notifier.dart';
import '../resources/routes_manager.dart';

class Session {
  final int id;
  final String deviceName;
  final String lastActive;
  final String fcmToken;

  Session({
    required this.id,
    required this.deviceName,
    required this.lastActive,
    required this.fcmToken,
  });

  // Factory constructor to create a Session from a JSON map
  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'],
      deviceName: json['device_name'],
      lastActive: 'Last active ${json['last_used_at']}',
      fcmToken: json['fcm_token'],
    );
  }
}

class ManageSessionsScreen extends ConsumerStatefulWidget {
  const ManageSessionsScreen({super.key});

  @override
  ConsumerState<ManageSessionsScreen> createState() => _ManageSessionsScreenState();
}

class _ManageSessionsScreenState extends ConsumerState<ManageSessionsScreen> {
  List<Session> sessions = [];
  bool isLoading = true;
  String? error;
  static const String _tokenKey = 'client_token';
  static const String _currentSessionIdKey = 'current_session_id'; // Key for the current session ID
  static const String _fcmTokenKey = 'fcm_token'; // Key for the FCM token

  @override
  void initState() {
    super.initState();
    _fetchSessions();
  }

  // Method to fetch sessions from the API
  Future<void> _fetchSessions() async {
    // Read the current locale from the provider
    final locale = ref.read(localeProvider);
    final String languageCode = locale.languageCode;

    final Dio _dio = Dio(
      BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': languageCode, // Pass the language code here
        },
      ),
    )..interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    Future<String?> getToken() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    }

    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        // If no token exists, assume user needs to log in
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            Routes.loginRoute,
                (Route<dynamic> route) => false,
          );
        }
        return;
      }

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/tokens',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      if (response.statusCode == 200) {
        final List<dynamic> sessionData = response.data['data']['sessions'];
        setState(() {
          sessions = sessionData.map((json) => Session.fromJson(json)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          error = 'Failed to load sessions. Status code: ${response.statusCode}';
          isLoading = false;
        });
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Handle 401 Unauthorized error specifically
        log('Token is invalid or expired. Navigating to login screen.');
        final authService = ref.read(authServiceProvider);
        await authService.signOut(ref); // Perform client-side logout
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            Routes.loginRoute,
                (Route<dynamic> route) => false,
          );
        }
      } else {
        setState(() {
          error = 'Failed to connect to the server: ${e.message}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'An unexpected error occurred: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _logoutSession(int sessionId) async {
    // Read the current locale from the provider
    final locale = ref.read(localeProvider);
    final String languageCode = locale.languageCode;

    final Dio _dio = Dio(
      BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': languageCode, // Pass the language code here
        },
      ),
    )..interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    Future<String?> getToken() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    }

    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        log('No token found for logout.');
        return;
      }

      // Assuming your API has a logout endpoint like this. Adjust as needed.
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/auth/session_logout',
        data: {
          'session_id': sessionId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        log('Session with ID $sessionId logged out successfully.');
        // Refresh the session list after a successful logout
        _fetchSessions();
        if (mounted) {
          // Optionally show a success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Session logged out successfully.')),
          );
        }
      } else {
        log('Failed to log out session. Status code: ${response.statusCode}');
        if (mounted) {
          // Optionally show an error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to log out: ${response.statusMessage}')),
          );
        }
      }
    } on DioException catch (e) {
      log('DioException during logout: ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to connect to the server: ${e.message}')),
        );
      }
    } catch (e) {
      log('An unexpected error occurred during logout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      }
    }
  }


  Future<String?> _getCurrentFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fcmTokenKey);
  }

  void _showLogoutBottomSheet(BuildContext context, Session session) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.phone_android,
                    color: Colors.black,
                    size: 25,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.deviceName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Divider(
                          indent: 20,
                          endIndent: 20,
                          thickness: 0.5,
                          color: Colors.grey,
                        ),
                        Row(
                          children: [
                            const Icon(Icons.circle, color: Colors.grey),
                            const SizedBox(width: 10),
                            Text(
                              session.lastActive,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 50.0),
                      child: Center(
                        child: SizedBox(
                          width: 100,
                          child: ElevatedButton(

                            onPressed: () async {
                              // Close the bottom sheet immediately to avoid context issues.
                              Navigator.of(context).pop();

                              final authService = ref.read(authServiceProvider);
                              final currentFcmToken = await _getCurrentFcmToken();

                              if (session.fcmToken == currentFcmToken) {
                                // This is the current device. Perform a full local logout.
                                await authService.signOut(ref);

                                // After a successful logout, navigate to the login screen.
                                if (mounted) {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    Routes.loginRoute,
                                        (Route<dynamic> route) => false,
                                  );
                                }
                              } else {
                                // This is another device. Log it out remotely.
                                await _logoutSession(session.id);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'Logout',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: 100,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context); // Close the bottom sheet
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.black, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title:  Text(
          'Manage_Active_Sessions'.tr(),
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500, color: Colors.black),
        ),
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Tap_device_logout'.tr(),
              style: TextStyle(
                color: Colors.blue[700],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                ? Center(child: Text(error!))
                : ListView.separated(
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    leading: const Icon(
                      Icons.phone_android,
                      color: Colors.black,
                      size: 25,
                    ),
                    title: Text(
                      session.deviceName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      session.lastActive,
                      style: const TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                    onTap: () {
                      _showLogoutBottomSheet(context, session);
                    },
                  ),
                );
              },
              separatorBuilder: (context, index) => const Divider(
                color: Colors.black54,
                height: 1,
                thickness: 1,
                indent: 20,
                endIndent: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}