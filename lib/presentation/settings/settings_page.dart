import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../Notifications/Notification_screen.dart';
import '../School_bus/subscription_code_entry.dart';
import '../complaint/complaint.dart';
import '../map/map_page.dart';
import '../map/map_screen.dart';
import '../map/search_location_screen.dart';

class SettingsScreen extends StatelessWidget {

  final List<_SettingsItem> settingsItems = [
    _SettingsItem(title: 'complain', destination: ComplaintSupportScreen()),
    _SettingsItem(title: 'Maps Again', destination: MapScreen()),
    _SettingsItem(title: 'maps', destination: MapPage()),
    _SettingsItem(title: 'location search', destination: SearchLocationScreen()),
    _SettingsItem(title: 'enter School Bus Service code', destination: SubscriptionCodeScreen()),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: ListView.separated(
        itemCount: settingsItems.length,
        separatorBuilder: (_, __) => Divider(height: 1),
        itemBuilder: (context, index) {
          final item = settingsItems[index];
          return ListTile(
            title: Text(item.title),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => item.destination),
            ),
          );
        },
      ),
    );
  }
}

class _SettingsItem {
  final String title;
  final Widget destination;

  _SettingsItem({required this.title, required this.destination});
}


