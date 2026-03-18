import 'chat_message_model.dart';

class ChatConversationModel {
  const ChatConversationModel({
    required this.id,
    required this.targetId,
    required this.type,
    required this.participantName,
    required this.subtitle,
    required this.messages,
    required this.updatedAt,
  });

  final String id;
  final String targetId;
  final String type;
  final String participantName;
  final String subtitle;
  final List<ChatMessageModel> messages;
  final DateTime updatedAt;

  String get lastMessagePreview =>
      messages.isEmpty ? 'Start the conversation' : messages.last.text;

  factory ChatConversationModel.fromMap(Map<String, dynamic> map) {
    return ChatConversationModel(
      id: map['id'] as String,
      targetId: map['targetId'] as String,
      type: map['type'] as String,
      participantName: map['participantName'] as String,
      subtitle: map['subtitle'] as String,
      messages: (map['messages'] as List<dynamic>? ?? [])
          .map((item) => ChatMessageModel.fromMap(item as Map<String, dynamic>))
          .toList(),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetId': targetId,
      'type': type,
      'participantName': participantName,
      'subtitle': subtitle,
      'messages': messages.map((item) => item.toMap()).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  ChatConversationModel copyWith({
    String? id,
    String? targetId,
    String? type,
    String? participantName,
    String? subtitle,
    List<ChatMessageModel>? messages,
    DateTime? updatedAt,
  }) {
    return ChatConversationModel(
      id: id ?? this.id,
      targetId: targetId ?? this.targetId,
      type: type ?? this.type,
      participantName: participantName ?? this.participantName,
      subtitle: subtitle ?? this.subtitle,
      messages: messages ?? this.messages,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
