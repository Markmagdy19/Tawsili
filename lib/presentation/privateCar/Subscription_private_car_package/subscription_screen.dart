
import 'package:flutter/material.dart';
import '../PrivateCar_subscription/private_car.dart';
import 'active_subscriptions.dart'; // Ensure this import path is correct

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FF),
      body: Column(
        children: [
          const HeaderSection(),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ToggleTabs(),
                  SizedBox(height: 20),
                  Text(
                    "Here you can view\nYour subscription details & Manage your Rides.",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 20),
                  SubscriptionTile(
                    title: "Private Car Package # 1",
                    id: "12KH769U", // This ID should match what your API expects
                  ),
                  SubscriptionTile(
                    title: "Private Car Package # 2",
                    id: "04BK0768U", // This ID should match what your API expects
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 50, 16, 20),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE7F1FF), Color(0xFFD9E7FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.arrow_back, color: Colors.black),
              SizedBox(width: 10),
              Text(
                'Private Car Service',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 25,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivateCarServiceScreen()),
              );
            },
            child: Row(
              children: [
                Image.asset(
                  'assets/images/png/plus.square.on.square.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Add another Package Subscription",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16)
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ToggleTabs extends StatefulWidget {
  const ToggleTabs({super.key});

  @override
  State<ToggleTabs> createState() => _ToggleTabsState();
}

class _ToggleTabsState extends State<ToggleTabs> {
  bool active = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          _buildTab("Active Subscriptions", active, () {
            setState(() => active = true);
          } ,Icons.recycling),
          _buildTab("Cancelled", !active, () {
            setState(() => active = false);
          },Icons.cancel),
        ],
      ),
    );
  }

  Widget _buildTab(String title, bool selected, VoidCallback onTap, IconData iconData) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? Colors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                iconData,
                size: 18,
                color: selected ? Colors.white : Colors.black54,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }}


class SubscriptionTile extends StatelessWidget {
  final String title;
  final String id;

  const SubscriptionTile({super.key, required this.title, required this.id});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("Subscription ID Number\n$id"),
      trailing: const Icon(Icons.chevron_right),
      isThreeLine: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ActivePrivateCarSubscription(
              subscriptionTitle: title, // <--- Pass title
              subscriptionId: id,       // <--- Pass id
            ),
          ),
        );
      },
    );
  }
}