class ChatResponse {
  final String message;
  final bool status;
  final ChatData data;

  ChatResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      message: json['message'],
      status: json['status'],
      data: ChatData.fromJson(json['data']),
    );
  }
}

class ChatData {
  final int id;
  final int timestamp;
  final int clientId;
  final String clientName;
  final int? agentId; // MODIFICATION: Changed to nullable int?
  final String agentName;
  final bool chatEnded;
  final List<ApiChatMessage> chat;

  ChatData({
    required this.id,
    required this.timestamp,
    required this.clientId,
    required this.clientName,
    this.agentId, // MODIFICATION: No longer required
    required this.agentName,
    required this.chatEnded,
    required this.chat,
  });

  factory ChatData.fromJson(Map<String, dynamic> json) {
    var list = json['chat'] as List;
    List<ApiChatMessage> chatList =
    list.map((i) => ApiChatMessage.fromJson(i)).toList();

    return ChatData(
      id: json['id'],
      timestamp: json['timestamp'],
      clientId: json['client_id'],
      clientName: json['client_name'],
      agentId: json['agent_id'], // This can now correctly handle null
      agentName: json['agent_name'],
      chatEnded: json['chat_ended'],
      chat: chatList,
    );
  }
}

class ApiChatMessage {
  final int idFrom;
  final String nameFrom;
  final int timestamp;
  final String content;
  final int type;
  final bool delivered;
  final bool chatEnded;
  final bool isAgent;

  ApiChatMessage({
    required this.idFrom,
    required this.nameFrom,
    required this.timestamp,
    required this.content,
    required this.type,
    required this.delivered,
    required this.chatEnded,
    required this.isAgent,
  });

  factory ApiChatMessage.fromJson(Map<String, dynamic> json) {
    return ApiChatMessage(
      idFrom: json['id_from'],
      nameFrom: json['name_from'],
      timestamp: json['timestamp'],
      content: json['content'],
      type: json['type'],
      delivered: json['delivered'],
      chatEnded: json['chat_ended'],
      isAgent: json['is_agent'],
    );
  }
}