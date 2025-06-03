import 'package:flutter/material.dart';

import '../../domain/models/Message/Message.dart';
import '../complaint/header.dart';
import 'Bubble_message.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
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

  void _handleSubmitted(String text) {
    if (text
        .trim()
        .isEmpty) return;
    _textController.clear();
    setState(() {
      _messages.add(
        Message(
          text: text,
          time:
          '${DateTime
              .now()
              .hour}:${DateTime
              .now()
              .minute
              .toString()
              .padLeft(2, '0')} ${DateTime
              .now()
              .hour < 12 ? 'Am' : 'Pm'}',
          isSender: true,
          senderName: 'Mark',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize:
        Size.fromHeight(MediaQuery
            .of(context)
            .size
            .height * 0.33),
        child: CommonHeader(
          title: 'Complaint & Support',
          subtitle: 'Help & Support.',
          selectedTab: 'chat',
          onBackButtonPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: <Widget>[
          // Add the "Today" button here as seen in the image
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