// In a widget where you want to test sending
import 'package:flutter/material.dart';

import 'notification_helper.dart'; // Ensure this import path is correct

class TestNotificationSender extends StatefulWidget {
  const TestNotificationSender({super.key});

  @override
  State<TestNotificationSender> createState() => _TestNotificationSenderState();
}

class _TestNotificationSenderState extends State<TestNotificationSender> {
  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Optional: Pre-fill with a known token for convenience during testing
    // _tokenController.text = "YOUR_DEVICE_TOKEN_HERE";
    _titleController.text = "Test Title";
    _bodyController.text = "This is a test notification body.";
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Test Notification')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _tokenController,
              decoration: const InputDecoration(labelText: 'Device Token'),
            ),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Notification Title'),
            ),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(labelText: 'Notification Body'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_tokenController.text.isNotEmpty) {
                  // Show a temporary message while sending
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sending notification...')),
                  );

                  // Await the result of the sendNotification call
                  bool success = await NotificationService.sendNotification(
                    _tokenController.text,
                    _titleController.text,
                    _bodyController.text,
                  );

                  // Clear the previous snackbar and show the final result
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success ? 'Notification sent successfully!' : 'Failed to send notification.',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a device token.')),
                  );
                }
              },
              child: const Text('Send Notification'),
            ),
          ],
        ),
      ),
    );
  }
}