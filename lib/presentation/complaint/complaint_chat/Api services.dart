// complaint_chat/Api services.dart

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../app/constants.dart';
import '../../../domain/models/Message/Message.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MessageService {
  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-Language': 'en',
      },
    ),
  )..interceptors.add(PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
  ));

  static const String _tokenKey = 'client_token';
  WebSocketChannel? _channel;
  String? _chatId;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Map<String, String>> initiateChat(String senderName) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      print('Initiating chat for sender: $senderName');
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/chat/create',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
        data: {
          'client_name': senderName,
        },
      );

      print('Initiate Chat API Response Status Code: ${response.statusCode}');
      print('Initiate Chat API Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true &&
            responseData['data'] != null &&
            responseData['data']['chat'] != null) {
          final chatData = responseData['data']['chat'];
          final String socketUrl = chatData['socket_url'] ?? '';
          final String socketChannel = chatData['socket_channel'] ?? '';

          // MODIFICATION START: The chat ID is now correctly extracted from the 'id' field
          _chatId = chatData['id']?.toString();
          print('Extracted Chat ID: $_chatId');
          // MODIFICATION END

          if (socketUrl.isNotEmpty && socketChannel.isNotEmpty) {
            return {
              'socket_url': socketUrl,
              'socket_channel': socketChannel,
            };
          } else {
            throw Exception(
                'Socket URL or Channel is missing from API response.');
          }
        } else {
          throw Exception(
              'Failed to get socket URL: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to initiate chat: ${response.statusCode}');
      }
    } catch (e) {
      print('Error initiating chat: $e');
      throw Exception('Error initiating chat: $e');
    }
  }

  Future<Map<String, dynamic>> sendMessageViaPost(String message) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }
    if (_chatId == null) {
      throw Exception('Chat ID not found. Please initiate a chat first.');
    }

    try {
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/chat/$_chatId/message',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
        data: {
          'message': message,
        },
      );

      print('sendMessageViaPost Response Status Code: ${response.statusCode}');
      print('sendMessageViaPost Response Data: ${response.data}');
      // MODIFICATION END

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData['data'] != null) {
          return responseData['data'];
        } else {
          throw Exception('Failed to send message: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to send message: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending message via POST: $e');
      throw Exception('Error sending message via POST: $e');
    }
  }

  void connectWebSocket(String url, String channelName,
      Function(dynamic) onMessageReceived) {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      print('WebSocket connected to: $url');

      _channel!.stream.listen(
            (rawMessage) {
          print('Incoming WebSocket Message: $rawMessage');
          final messageMap = jsonDecode(rawMessage);
          final event = messageMap['event'];

          if (event == 'pusher:connection_established') {
            print('Pusher connection established. Now subscribing...');
            final subscriptionMessage = jsonEncode({
              'event': 'pusher:subscribe',
              'data': {'channel': channelName}
            });
            _channel!.sink.add(subscriptionMessage);
            print('Sent subscription request for channel: $channelName');
          } else if (event == 'pusher_internal:subscription_succeeded') {
            print(
                'Successfully subscribed to channel: ${messageMap['channel']}');
          } else {
            if (messageMap.containsKey('data')) {
              final data = messageMap['data'];
              onMessageReceived(data is String ? data : jsonEncode(data));
            }
          }
        },
        onDone: () {
          print('WebSocket disconnected');
          _channel = null;
        },
        onError: (error) {
          print('WebSocket error: $error');
        },
      );
    } catch (e) {
      print('Error connecting to WebSocket: $e');
      throw Exception('Error connecting to WebSocket: $e');
    }
  }

  void sendMessageViaWebSocket(
      Map<String, dynamic> messageData, String channelName) {
    if (_channel != null) {
      final messageToSend = jsonEncode({
        'event': 'client-NewChatMessage',
        'channel': channelName,
        'data': messageData
      });
      _channel!.sink.add(messageToSend);
      print('Message sent via WebSocket: $messageToSend');
    } else {
      print('WebSocket not connected. Cannot send message.');
    }
  }

  void disconnectWebSocket() {
    _channel?.sink.close();
    _channel = null;
    print('WebSocket closed.');
  }

  Future<List<Message>> getChatHistory() async {
    try {
      print('Fetching chat history...');

      final response =
      await _dio.get('${Constants.baseUrl}/v1/support/chat/1');

      print('Chat History API Response Status Code: ${response.statusCode}');
      print('Chat History API Response Data: ${response.data}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true &&
            responseData['data'] != null &&
            responseData['data']['chat'] != null) {
          final List<dynamic> chatMessages =
          responseData['data']['chat']['chat'];
          return chatMessages.map((jsonMessage) {
            final int timestampMs = jsonMessage['timestamp'];
            final DateTime dateTime =
            DateTime.fromMillisecondsSinceEpoch(timestampMs);
            final String formattedTime =
                '${dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour < 12 ? 'Am' : 'Pm'}';

            return Message(
              text: jsonMessage['content'] ?? '',
              time: formattedTime,
              isSender: !(jsonMessage['is_agent'] ?? false),
              senderName: jsonMessage['name_from'] ?? '',
            );
          }).toList();
        } else {
          throw Exception(
              'Failed to get chat history: ${responseData['message']}');
        }
      } else {
        throw Exception(
            'Failed to fetch chat history: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching chat history: $e');
      throw Exception('Error fetching chat history: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchComplaintCategories() async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please log in.');
      }

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/complaint-categories',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true &&
            responseData['data'] != null &&
            responseData['data']['categories'] != null) {
          return List<Map<String, dynamic>>.from(
              responseData['data']['categories']);
        } else {
          throw Exception(
              'Failed to get complaint categories: ${responseData['message']}');
        }
      } else {
        throw Exception(
            'Failed to fetch complaint categories: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching complaint categories: $e');
      throw Exception('Error fetching complaint categories: $e');
    }
  }
}
