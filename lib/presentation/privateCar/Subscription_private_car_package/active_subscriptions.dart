import 'package:flutter/material.dart';
import '../../resources/routes_manager.dart';
import 'api-service-time.dart';

class ActivePrivateCarSubscription extends StatefulWidget {
  final String subscriptionTitle;
  final String subscriptionId;

  const ActivePrivateCarSubscription({
    super.key,
    required this.subscriptionTitle,
    required this.subscriptionId,
  });

  @override
  State<ActivePrivateCarSubscription> createState() => _ActivePrivateCarSubscriptionState();
}

class _ActivePrivateCarSubscriptionState extends State<ActivePrivateCarSubscription> {
  String _upcomingRideTime = 'Loading...'; // Initial state for the time
  late ApiServices _apiService; // Declare ApiService instance

  @override
  void initState() {
    super.initState();
    _apiService = ApiServices(); // Initialize ApiService
    _fetchUpcomingRideTime(); // Fetch the time when the widget initializes
  }

  Future<void> _fetchUpcomingRideTime() async {
    try {
      final time = await _apiService.fetchUpcomingRideTime(widget.subscriptionId);
      setState(() {
        _upcomingRideTime = time;
      });
    } catch (e) {
      setState(() {
        _upcomingRideTime = 'Error: Failed to load time. Check API configuration/network.';
      });
      print('--- API Fetch Error Details ---');
      print('Exception type: ${e.runtimeType}');
      print('Error message: $e');
      print('-------------------------------');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Private Car Service',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Active Subscriptions / ${widget.subscriptionTitle} / ID: ${widget.subscriptionId}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      leading: const Icon(Icons.description, color: Colors.black54),
                      title: const Text(
                        'Subscription ',
                        style: TextStyle(fontSize: 16),
                      ),
                      trailing: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Details & Receipt',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        // Handle subscription details tap
                      },
                    ),
                  ),
                  const Divider(),
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      leading: const Icon(Icons.thumb_down_alt_outlined, color: Colors.black54),
                      title: const Text(
                        'Submit a ',
                        style: TextStyle(fontSize: 16),
                      ),
                      trailing: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Complaint',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        // Handle submit complaint tap
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_car, color: Colors.blue),
                        const SizedBox(width: 10),
                        Expanded( // <--- Wrapped in Expanded to make it flexible
                          child: Text(
                            'Your Upcoming Ride', // <--- Combined the two Text widgets
                            style: const TextStyle( // Make const for efficiency if possible
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                            overflow: TextOverflow.ellipsis, // Optional: add ellipsis if text is too long
                          ),
                        ),
                        const Spacer(), // This spacer will take remaining space and push time to right
                        Text(
                          _upcomingRideTime, // Display the fetched time here
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ExpansionTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Reschedule Your Upcoming Ride'),
                    onExpansionChanged: (bool expanded) {
                      // Handle expansion
                    },
                    children: const <Widget>[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Text('Options to reschedule will appear here.'),
                      ),
                    ],
                  ),
                  ExpansionTile(
                    leading: const Icon(Icons.remove_circle_outline),
                    title: const Text('Cancel Your Upcoming Ride'),
                    onExpansionChanged: (bool expanded) {
                      // Handle expansion
                    },
                    children: const <Widget>[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Text('Options to cancel will appear here.'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, Routes.CancelRoute);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Cancel My Subscription',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}