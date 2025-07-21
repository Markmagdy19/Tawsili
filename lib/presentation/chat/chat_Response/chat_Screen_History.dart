import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // For date formatting

import '../../../app/constants.dart';
import '../../../domain/models/Message/Message.dart';
import '../Bubble_message.dart';
import 'chat_Response.dart';



class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Message> _messages = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchChatMessages();
  }

  Future<void> _fetchChatMessages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });


    const String apiUrl = '${Constants.baseUrl}/v1/support/chat/1';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final chatResponse = ChatResponse.fromJson(jsonResponse);

        if (chatResponse.status) {
          final List<Message> fetchedMessages = chatResponse.data.chat.map((apiMsg) {
            // Convert timestamp to readable time
            final dateTime = DateTime.fromMillisecondsSinceEpoch(apiMsg.timestamp);
            final formattedTime = DateFormat('h:mm a').format(dateTime);

            return Message(
              text: apiMsg.content,
              time: formattedTime,
              isSender: !apiMsg.isAgent, // If it's not an agent, it's the sender (client)
              senderName: apiMsg.isAgent ? null : chatResponse.data.clientName, // Use client_name for sender, null for agent
            );
          }).toList();

          setState(() {
            _messages = fetchedMessages;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = chatResponse.message;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load chat messages: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
Navigator.pop(context);          },
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chats',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Text(
              'Private Car Plan #1 - ID 12KH769U',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 80, // Adjust height as needed
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage),
            ElevatedButton(
              onPressed: _fetchChatMessages,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          return MessageBubble(message: _messages[index]);
        },
      ),
    );
  }
}

// Ensure you have a main function to run this:
// void main() {
//   runApp(MaterialApp(
//     home: ChatScreen(),
//   ));
// }