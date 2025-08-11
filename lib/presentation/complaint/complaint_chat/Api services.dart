// complaint_chat/Api services.dart (This is the file named 'Api services.dart' from the prompt)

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

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }  WebSocketChannel? _channel;

  Future<String> initiateChat(String senderName) async {

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      print('Initiating chat for sender: $senderName');
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/chat',
        options: Options(
            headers: {
              'Authorization': 'Bearer $token',
            }
        ),
        data: {

          'client_name': senderName,
        },
      );

      print('Initiate Chat API Response Status Code: ${response.statusCode}');
      print('Initiate Chat API Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData['data'] != null && responseData['data']['chat'] != null) {
          return responseData['data']['chat']['socket_url'];
        } else {
          throw Exception('Failed to get socket URL: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to initiate chat: ${response.statusCode}');
      }
    } catch (e) {
      print('Error initiating chat: $e');
      throw Exception('Error initiating chat: $e');
    }
  }

  void connectWebSocket(String url, Function(dynamic) onMessageReceived) {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _channel!.stream.listen(
            (message) {
          print('Incoming WebSocket Message: $message');
          onMessageReceived(message);
        },
        onDone: () {
          print('WebSocket disconnected');
          _channel = null;
        },
        onError: (error) {
          print('WebSocket error: $error');
        },
      );
      print('WebSocket connected to: $url');
    } catch (e) {
      print('Error connecting to WebSocket: $e');
      throw Exception('Error connecting to WebSocket: $e');
    }
  }

  void sendMessageViaWebSocket(String text) {
    if (_channel != null) {
      _channel!.sink.add(text);
      print('Message sent via WebSocket: $text');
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

      final response = await _dio.get('${Constants.baseUrl}/v1/support/chat/1');

      print('Chat History API Response Status Code: ${response.statusCode}');
      print('Chat History API Response Data: ${response.data}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData['data'] != null && responseData['data']['chat'] != null) {
          final List<dynamic> chatMessages = responseData['data']['chat']['chat'];
          return chatMessages.map((jsonMessage) {
            final int timestampMs = jsonMessage['timestamp'];
            final DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestampMs);
            final String formattedTime = '${dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour < 12 ? 'Am' : 'Pm'}';

            return Message(
              text: jsonMessage['content'] ?? '',
              time: formattedTime,
              isSender: !(jsonMessage['is_agent'] ?? false),
              senderName: jsonMessage['name_from'] ?? '',
            );
          }).toList();
        } else {
          throw Exception('Failed to get chat history: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to fetch chat history: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching chat history: $e');
      throw Exception('Error fetching chat history: $e');
    }
  }

  Future<Message> sendInitialHttpMessage(String text, String senderName) async {
    try {
      print('Sending initial HTTP message...');
      final response = await _dio.post(
        '${Constants.baseUrl1}/client/chat',
        data: {
          'text': text,
          'senderName': senderName,
        },
      );

      print('Send Initial HTTP Message API Response Status Code: ${response.statusCode}');
      print('Send Initial HTTP Message API Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Message.fromJson(response.data);
      } else {
        throw Exception('Failed to send initial HTTP message: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending initial HTTP message: $e');
      throw Exception('Error sending initial HTTP message: $e');
    }
  }


  Future<List<Map<String, dynamic>>> fetchComplaintCategories() async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please log in.');
      }


      final response = await _dio.get(
        '${Constants.baseUrl1}/client/complaint-categories', // Replace with your actual API endpoint
        options: Options(
            headers: {
              'Authorization': 'Bearer $token',
            }
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData['data'] != null && responseData['data']['categories'] != null) {
          // Cast the list to the expected type
          return List<Map<String, dynamic>>.from(responseData['data']['categories']);
        } else {
          throw Exception('Failed to get complaint categories: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to fetch complaint categories: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching complaint categories: $e');
      throw Exception('Error fetching complaint categories: $e');
    }
  }
}