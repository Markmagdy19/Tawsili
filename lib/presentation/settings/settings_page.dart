import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Authentication/Login/auth_service-login.dart';
import '../Authentication/Login/login_page.dart';
import '../School_bus/subscription_code_entry.dart';
import '../complaint/complaint.dart';
import '../live_tracking/live_tracking_page-priv-car.dart';
import '../live_tracking/map.dart';
import '../map/map_page.dart';
import '../map/private/search_location_screen_priv_car.dart';
import '../../app/utils.dart';



class SettingsScreen extends ConsumerWidget {

  final List<_SettingsItem> settingsItems = [
    _SettingsItem(title: 'complain', destination: ComplaintSupportScreen()),
    _SettingsItem(title: 'Maps Again', destination: MapSscreen()),
    _SettingsItem(title: 'maps', destination: LiveTrackingPage()),
    _SettingsItem(title: 'location search', destination: SearchLocationScreen()),
    _SettingsItem(title: 'enter School Bus Service code', destination: SubscriptionCodeScreen()),
    _SettingsItem(title: 'Logout', isLogout: true),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) { // Add WidgetRef ref
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')), // Added const
      body: ListView.separated(
        itemCount: settingsItems.length,
        separatorBuilder: (_, __) => const Divider(height: 1), // Added const
        itemBuilder: (context, index) {
          final item = settingsItems[index];
          return ListTile(
            title: Text(item.title),
            trailing: const Icon(Icons.arrow_forward_ios), // Added const
            onTap: () async {
              if (item.isLogout) {
                // Handle logout
                Dialogs.showProgressBar(context); // Show a progress bar
                try {
                  await ref.read(authServiceProvider).signOut();
                  if (context.mounted) {
                    Navigator.pop(context); // Dismiss the progress bar
                    // Navigate to the login screen and remove all previous routes
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => SignInScreen()),
                          (Route<dynamic> route) => false,
                    );
                    Dialogs.showSnackbar(context, 'Signed out successfully!');
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context); // Dismiss the progress bar
                    Dialogs.showSnackbar(context, 'Failed to sign out: $e');
                  }
                }
              } else {
                // For other settings items, navigate as usual
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => item.destination!), // destination can now be null
                );
              }
            },
          );
        },
      ),
    );
  }
}

class _SettingsItem {
  final String title;
  final Widget? destination; // Make destination nullable
  final bool isLogout; // New flag for logout

  _SettingsItem({required this.title, this.destination, this.isLogout = false});
}