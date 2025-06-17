import 'dart:convert'; // Import for JSON decoding

import 'package:flutter/material.dart';
import '../../domain/models/Message/Message.dart';
import '../complaint/test.dart';
import 'Api services.dart';
import 'Bubble_message.dart';
import '../complaint/complaint.dart';
import '../resources/color_manager.dart';

class ComplainChatScreen extends StatefulWidget {
  const ComplainChatScreen({super.key});

  @override
  State<ComplainChatScreen> createState() => _ComplainChatScreenState();
}

class _ComplainChatScreenState extends State<ComplainChatScreen>
    with SingleTickerProviderStateMixin {
  final List<Message> _messages = [
    Message(
      text: "el mafroud yeage mn el backend",
      time: '8:35 Am',
      isSender: true,
      senderName: 'Mark',
    ),
    Message(
      text: 'Hii Mark',
      time: '8:36 Am',
      isSender: true,
      senderName: 'Mark',
    ),
    Message(
      text: '3amel ehhh',
      time: '8:35 Am',
      isSender: false,
    ),
    Message(
      text: 'ya welcome',
      time: '8:36 Am',
      isSender: false,
    ),
  ];

  final TextEditingController _textController = TextEditingController();
  final MessageService _messageService = MessageService();

  int _selectedIndex = 1; // Keep chat tab selected by default
  String? _socketUrl; // To store the obtained socket URL

  @override
  void initState() {
    super.initState();
    _initiateChatAndConnectWebSocket();
  }

  Future<void> _initiateChatAndConnectWebSocket() async {
    const String senderName = 'Mark'; // Replace with actual user's name
    try {
      _socketUrl = await _messageService.initiateChat(senderName);
      if (_socketUrl != null) {
        _messageService.connectWebSocket(_socketUrl!, (message) {
          _handleIncomingWebSocketMessage(message);
        });
      }
    } catch (e) {
      print('Error initializing chat and WebSocket: $e');
      // Handle error, e.g., show a snackbar to the user
    }
  }

  void _handleIncomingWebSocketMessage(dynamic message) {
    // Assuming the incoming message is a JSON string representing a Message object
    try {
      final decodedMessage = jsonDecode(message);
      // You'll need to adapt this based on the actual structure of messages
      // received from your WebSocket.
      // For demonstration, let's assume the backend sends messages in a similar
      // format to your Message model, but with an 'is_sender' field.
      final incomingMessage = Message(
        text: decodedMessage['text'] ?? 'No text',
        time: decodedMessage['time'] ?? 'Unknown time', // Backend should send timestamp
        isSender: decodedMessage['sender_id'] != null, // Example: check sender_id
        senderName: decodedMessage['sender_name'] ?? 'Support',
      );
      setState(() {
        _messages.add(incomingMessage);
      });
    } catch (e) {
      print('Error decoding WebSocket message: $e');
    }
  }

  @override
  void didUpdateWidget(covariant ComplainChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _textController.dispose();
    _messageService.disconnectWebSocket(); // Disconnect WebSocket on dispose
    super.dispose();
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    final String senderName = 'Mark'; // Replace with actual user's name

    // Optimistically add the message to the UI
    setState(() {
      _messages.add(
        Message(
          text: text,
          time:
          '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour < 12 ? 'Am' : 'Pm'}',
          isSender: true,
          senderName: senderName,
        ),
      );
    });
    _textController.clear();

    // Send the message via WebSocket
    if (_socketUrl != null) {
      // You might need to send a JSON string with more details based on your backend's expectation
      final messageToSend = jsonEncode({
        'text': text,
        'senderName': senderName,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        // Add other relevant fields your backend expects
      });
      _messageService.sendMessageViaWebSocket(messageToSend);
    } else {
      print('WebSocket not connected. Message not sent.');
      // Handle error: e.g., show a snackbar that chat is not ready
    }
  }

  // Method to handle tab taps for the complaint/chat switch
  void _onTabTapped(int index) {
    if (_selectedIndex == index) return; // If already selected, do nothing

    setState(() {
      _selectedIndex = index; // Simply update the selected index
    });

    if (index == 0) {
      // Navigate to ComplaintSupportScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ComplaintSupportScreen()),
      );
    } else {
      // Stay on ChatScreen
      // No navigation needed if already on this screen, but we ensure state is updated
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    const double headerHeight = 200.0;
    const double tabBarHeight = 63.0;
    const double outerBorderRadius = 70.5; // From complaint.dart for the outer header curve
    const double selectedTabWidth = 311.0; // Desired fixed width for the selected tab

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Integrated Header Section
            SizedBox(
              height: headerHeight,
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(screenWidth, headerHeight),
                    painter: HeaderCurvePainter(), // Using the painter from complaint.dart
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15.0, 30.0, 42.0, 16.0), // Adjusted padding to match complaint.dart
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back, color: Colors.black), // Changed to Icons.arrow_back to match complaint.dart
                              onPressed: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Complaint & Support', // Fixed title
                              style: TextStyle(
                                color: ColorManager.darkGray,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Padding(
                          padding: EdgeInsets.only(left: 20.0), // Adjusted padding to match complaint.dart
                          child: Text(
                            'Help & Support.', // Fixed subtitle
                            style: TextStyle(color: Colors.black54, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 15, // Adjusted to align correctly with the design (from complaint.dart)
                    right: 0,
                    bottom: -13, // Adjusted to align correctly with the design (from complaint.dart)
                    child: Container(
                      height: tabBarHeight,
                      width: screenWidth,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(outerBorderRadius)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start, // Align tabs to the start
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Complaint tab
                          if (_selectedIndex == 0) // If Complaint tab is selected
                            SizedBox(
                              width: selectedTabWidth, // Fixed width when selected
                              child: _buildTab(
                                isSelected: true,
                                onTap: () => _onTabTapped(0),
                                iconPath: 'assets/images/png/file-dislike.png',
                                label: 'Submit a ',
                                boldLabel: 'Complaint',
                              ),
                            )
                          else // If Complaint tab is not selected
                            Expanded( // Expands to fill remaining space
                              child: _buildTab(
                                isSelected: false,
                                onTap: () => _onTabTapped(0),
                                iconPath: 'assets/images/png/file-dislike.png',
                                label: 'Submit a ',
                                boldLabel: 'Complaint',
                              ),
                            ),
                          // Chat tab
                          if (_selectedIndex == 1)
                            SizedBox(
                              width: selectedTabWidth, // Fixed width when selected
                              child: _buildTab(
                                isSelected: true,
                                onTap: () => _onTabTapped(1),
                                iconPath: 'assets/images/png/headset.png',
                                label: '',
                                boldLabel: 'Chat',
                              ),
                            )
                          else // If Chat tab is not selected
                            Expanded( // Expands to fill remaining space
                              child: _buildTab(
                                isSelected: false,
                                onTap: () => _onTabTapped(1),
                                iconPath: 'assets/images/png/headset.png',
                                label: '',
                                boldLabel: 'Chat',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // "Today" button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Today',
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: _messages.length,
                itemBuilder: (BuildContext context, int index) {
                  final message = _messages[index];
                  return MessageBubble(message: message);
                },
              ),
            ),
            // The styled message input box
            _buildTextComposer(),
          ],
        ),
      ),
    );
  }

  // Widget to build individual tabs (Complaint and Chat) - Copied from complaint.dart
  Widget _buildTab({required bool isSelected, required VoidCallback onTap, required String iconPath, required String label, required String boldLabel}) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: isSelected ? TCustomIndicatorPainter() : TSelectedCategoryPainter(isSelected: isSelected),
        child: Container(
          height: 63,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(iconPath, color: isSelected ? ColorManager.blue : Colors.black, width: 40, height: 40),
              const SizedBox(width: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: label, style: TextStyle(fontSize: 16, color: isSelected ? ColorManager.blue : Colors.black)),
                    TextSpan(text: boldLabel, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.blue : Colors.black)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextComposer() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(30),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        onSubmitted: _handleSubmitted,
                        decoration: const InputDecoration(
                          hintText: 'Type here...',
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => print('Attachment icon pressed'),
                      child: Image.asset(
                        'assets/images/png/upload-one.png',
                        height: 24,
                        width: 24,
                        color: Colors.black54, // Optional: apply tint
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(10), // Padding to fit image nicely
              child: GestureDetector(
                onTap: () => _handleSubmitted(_textController.text),
                child: Image.asset(
                  'assets/images/png/send.png',
                  height: 20,
                  width: 20,
                  color: Colors.white, // Optional: white tint
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeaderCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
    Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFEEF6FF),
          Color(0xFF1877F2),
        ], // Light blue gradient
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Updated CurvedTabClipper to match the curve.png image (concave left side for tabs) - Copied from complaint.dart
class CurvedTabClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double concaveDepth = 30.0;
    double deepestPointX = -15.0;

    Path path = Path();

    path.moveTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(concaveDepth, size.height);

    path.quadraticBezierTo(
      deepestPointX,
      size.height / 2,
      concaveDepth,
      0,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}