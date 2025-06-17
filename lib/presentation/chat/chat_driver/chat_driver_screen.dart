import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../domain/models/Message/Message.dart';
import '../Bubble_message.dart'; // Import Google Fonts

class ChatDriverScreen extends StatefulWidget {
  const ChatDriverScreen({super.key});

  @override
  State<ChatDriverScreen> createState() => _ChatDriverScreenState();
}

class _ChatDriverScreenState extends State<ChatDriverScreen> {
  // Mock messages for demonstration
  final List<Message> _messages = [
    Message(
      senderName: 'Customer',
      text: 'Lorem ipsum dolor sit amet.',
      time: '8:35 am',
      isSender: true,
    ),
    Message(
      senderName: 'Mohamed',
      text: 'Lorem ipsum dolor.',
      time: '8:35 am',
      isSender: false,
    ),
    Message(
      senderName: 'Customer',
      text: 'Lorem ipsum dolor sit amet.',
      time: '8:35 am',
      isSender: true,
    ),
    Message(
      senderName: 'Customer',
      text: 'Lorem ipsum dolor sit amet.',
      time: '8:35 am',
      isSender: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mohamed Rezk',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'Silver BYD SUV  2847 ف ب ع',
                        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.call, color: Colors.white),
                      onPressed: () {
                        // Handle call action
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Chat Interface Section
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          return MessageBubble(message: _messages[index]);
                        },
                      ),
                    ),
                    // Message Input Field
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.grey.withOpacity(0.5)),
                              ),
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Type here...',
                                  hintStyle: GoogleFonts.poppins(color: Colors.grey),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  border: InputBorder.none,
                                ),
                                style: GoogleFonts.poppins(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.send, color: Colors.white),
                              onPressed: () {
                                // Handle send message action
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
