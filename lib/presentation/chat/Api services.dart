import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../app/constants.dart';
import '../../domain/models/Message/Message.dart';

class MessageService {
  final Dio _dio = Dio();
  WebSocketChannel? _channel;

  Future<String> initiateChat(String senderName) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl}/v1/support/chat',
        data: {
          'client_name': senderName,
        },
      );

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
      throw Exception('Error initiating chat: $e');
    }
  }

  void connectWebSocket(String url, Function(dynamic) onMessageReceived) {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _channel!.stream.listen(
            (message) {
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


  Future<Message> sendInitialHttpMessage(String text, String senderName) async {
    try {
      final response = await _dio.post(
        '${Constants.baseUrl}/v1/support/chat',
        data: {
          'text': text,
          'senderName': senderName,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Message.fromJson(response.data);
      } else {
        throw Exception('Failed to send initial HTTP message: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error sending initial HTTP message: $e');
    }
  }
}