import 'package:fbroadcast/fbroadcast.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

class SocketManager {
  static final SocketManager _singleton = SocketManager._internal();
  SocketManager._internal();

  static SocketManager get shared => _singleton;

  WebSocketChannel? _channel;
  final String _socketUrl = 'ws://your-websocket-server-url'; //i will Replace with Actual Socket URL

  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_socketUrl));
      if (kDebugMode) {
        print('WebSocket connected to: $_socketUrl');
      }
      _channel?.stream.listen(
            (message) {
          if (kDebugMode) {
            print('Received from WebSocket: $message');
          }
          // Handle incoming messages (e.g., car location updates)
          _handleSocketMessage(message);
        },
        onDone: () {
          if (kDebugMode) {
            print('WebSocket disconnected');
          }
          // Handle disconnect, maybe try to reconnect
        },
        onError: (error) {
          if (kDebugMode) {
            print('WebSocket error: $error');
          }
          // Handle errors
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error connecting to WebSocket: $e');
      }
    }
  }

  void sendMessage(Map<String, dynamic> data) {
    if (_channel != null) {
      _channel?.sink.add(jsonEncode(data));
    } else {
      if (kDebugMode) {
        print('WebSocket not connected, cannot send message.');
      }
    }
  }

  void _handleSocketMessage(dynamic message) {
    try {
      final Map<String, dynamic> decodedMessage = jsonDecode(message);
      // Assuming the message contains car UUID, latitude, longitude, and degree
      if (decodedMessage.containsKey('carUuid') &&
          decodedMessage.containsKey('latitude') &&
          decodedMessage.containsKey('longitude') &&
          decodedMessage.containsKey('degree')) {
        // Broadcast the car location update
        FBroadcast.instance().broadcast(
          "update_car_location_socket",
          value: decodedMessage,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error decoding WebSocket message: $e');
      }
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    if (kDebugMode) {
      print('WebSocket connection closed.');
    }
  }
}