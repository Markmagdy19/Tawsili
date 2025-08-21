import 'package:flutter/material.dart';

import '../../domain/models/Message/Message.dart';
class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        padding: const EdgeInsets.all(12.0),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75), // Limit bubble width
        decoration: BoxDecoration(
          color: message.isSender ? const Color(0xFFE3F2FD) : Colors.white, // Light blue for sender, white for receiver
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: message.isSender
              ? null // No shadow for sender as per image
              : [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2), // changes position of shadow
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (message.isSender)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.senderName!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 14.0,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.person_outline, // Or a more suitable user icon
                    size: 16,
                    color: Colors.black54,
                  ),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.headset_mic_outlined, // Headset icon for Team Support
                    size: 16,
                    color: Colors.blue,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Team Support',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      fontSize: 14.0,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8.0),
            Text(
              message.text,
              style: TextStyle(
                color: Colors.black87,
                fontSize: 14.0,
              ),
            ),
            const SizedBox(height: 4.0),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                message.time,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 10.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}