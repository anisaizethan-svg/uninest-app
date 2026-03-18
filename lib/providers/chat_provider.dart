import 'package:flutter/foundation.dart';

import '../models/chat_conversation_model.dart';
import '../models/chat_message_model.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider(List<ChatConversationModel> initialConversations)
    : _conversations = List<ChatConversationModel>.from(initialConversations);

  final List<ChatConversationModel> _conversations;

  List<ChatConversationModel> get conversations {
    final items = List<ChatConversationModel>.from(_conversations);
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  ChatConversationModel? findById(String id) {
    for (final conversation in _conversations) {
      if (conversation.id == id) {
        return conversation;
      }
    }
    return null;
  }

  ChatConversationModel openOrCreateConversation({
    required String targetId,
    required String type,
    required String participantName,
    required String subtitle,
    String? introMessage,
    String? participantId,
  }) {
    final conversationId = '${type}_$targetId';
    final index = _conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index != -1) {
      final existing = _conversations[index];
      final refreshed = existing.copyWith(
        participantName: participantName,
        subtitle: subtitle,
      );
      _conversations[index] = refreshed;
      notifyListeners();
      return refreshed;
    }

    final now = DateTime.now();
    final messages = <ChatMessageModel>[
      if (introMessage != null && introMessage.trim().isNotEmpty)
        ChatMessageModel(
          id: 'msg_${now.millisecondsSinceEpoch}',
          conversationId: conversationId,
          senderId: participantId ?? targetId,
          text: introMessage.trim(),
          sentAt: now,
          isMine: false,
        ),
    ];

    final conversation = ChatConversationModel(
      id: conversationId,
      targetId: targetId,
      type: type,
      participantName: participantName,
      subtitle: subtitle,
      messages: messages,
      updatedAt: now,
    );
    _conversations.insert(0, conversation);
    notifyListeners();
    return conversation;
  }

  void sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
    bool isMine = true,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = _conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index == -1) return;

    final now = DateTime.now();
    final conversation = _conversations[index];
    final updatedMessages = [
      ...conversation.messages,
      ChatMessageModel(
        id: 'msg_${now.microsecondsSinceEpoch}',
        conversationId: conversationId,
        senderId: senderId,
        text: trimmed,
        sentAt: now,
        isMine: isMine,
      ),
    ];

    _conversations[index] = conversation.copyWith(
      messages: updatedMessages,
      updatedAt: now,
    );
    notifyListeners();
  }

  void sendAutoReply({
    required String conversationId,
    required String participantId,
    required String text,
  }) {
    sendMessage(
      conversationId: conversationId,
      senderId: participantId,
      text: text,
      isMine: false,
    );
  }
}
