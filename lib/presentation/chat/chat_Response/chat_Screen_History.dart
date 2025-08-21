// chat_Screen_History.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants.dart';
import '../../../domain/models/Message/Message.dart';
import '../../Authentication/Login/auth_service-login.dart';
import '../Bubble_message.dart';
import 'chat_Response.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  List<Message> _messages = [];
  bool _isLoading = true;
  String _errorMessage = '';
  late final Dio _dio;

  @override
  void initState() {
    super.initState();
    _dio = Dio();
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    // Call the fetch method after the frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchChatMessages(widget.chatId);
    });
  }

  Future<void> _fetchChatMessages(String chatID) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final String apiUrl = '${Constants.baseUrl1}/client/support/chat/$chatID';

    try {
      final authService = ref.read(authServiceProvider);
      final String? token = await authService.getToken();

      if (token == null) {
        setState(() {
          _errorMessage = 'User is not authenticated. Please log in.';
          _isLoading = false;
        });
        return;
      }

      final response = await _dio.get(
        apiUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      final Map<String, dynamic> jsonResponse;
      if (response.data is String) {
        jsonResponse = json.decode(response.data);
      } else {
        jsonResponse = response.data;
      }

      final chatResponse = ChatResponse.fromJson(jsonResponse);

      if (chatResponse.status) {
        final List<Message> fetchedMessages = chatResponse.data.chat.map((apiMsg) {
          final dateTime = DateTime.fromMillisecondsSinceEpoch(apiMsg.timestamp);
          final formattedTime = DateFormat('h:mm a').format(dateTime);

          return Message(
            text: apiMsg.content,
            time: formattedTime,
            isSender: !apiMsg.isAgent,
            senderName: apiMsg.isAgent ? "Support" : chatResponse.data.clientName,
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
    } on DioException catch (e) {
      setState(() {
        _errorMessage = 'Failed to load chat messages: ${e.message}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (rest of the build method is unchanged)
    return Scaffold(

      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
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
            SizedBox(height:10),
            Text(
              'Private Car Plan #1 - ID 12KH769U',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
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
              onPressed: () => _fetchChatMessages(widget.chatId),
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