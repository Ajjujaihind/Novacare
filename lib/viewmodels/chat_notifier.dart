import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../core/logger/talker.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../repositories/chat_repository.dart';
import '../services/context_service.dart';
import '../services/storage_services.dart';

part 'chat_notifier.freezed.dart';
part 'chat_notifier.g.dart';

@freezed
class ChatState with _$ChatState {
  const factory ChatState({
    ConversationModel? currentConversation,
    @Default(false) bool isLoading,
    String? error,
  }) = _ChatState;
}

@riverpod
class ChatNotifier extends _$ChatNotifier {
  late final ChatRepository _chatRepository;
  late final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  @override
  ChatState build() {
    _chatRepository = ref.watch(chatRepositoryProvider);
    _storageService = ref.watch(storageServiceProvider);
    return const ChatState();
  }

  Future<void> initConversation({ConversationModel? existing}) async {
    if (existing != null) {
      state = ChatState(currentConversation: existing);
      return;
    }

    final welcomeMessage = MessageModel(
      id: _uuid.v4(),
      text:
          "Hello, i am your personal wellness assistant. How can i help you?",
      isUser: false,
      timestamp: DateTime.now(),
      messageType: "welcome",
    );

    final conversation = ConversationModel(
      id: _uuid.v4(),
      messages: [welcomeMessage],
      title: 'New Chat',
      createdAt: DateTime.now(),
      lastUpdatedAt: DateTime.now(),
      userContent: {},
    );

    state = ChatState(currentConversation: conversation);
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || state.isLoading) return;

    appTalker.info('User message: $text');

    final newContext = ContextService.extractMedicalContext(message: text);
    final updatedContext = ContextService.mergeContext(
      existingContext: state.currentConversation!.userContent,
      newContext: newContext,
    );

    final userMessage = MessageModel(
      id: _uuid.v4(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      messageType: _chatRepository.extractMessageType(text),
    );

    final updatedMessages = List<MessageModel>.from(
      state.currentConversation!.messages,
    )..add(userMessage);

    state = state.copyWith(
      currentConversation: state.currentConversation!.copyWith(
        messages: updatedMessages,
        userContent: updatedContext,
        lastUpdatedAt: DateTime.now(),
      ),
      isLoading: true,
      error: null,
    );

    try {
      final response = await _chatRepository.sendMessage(
        state.currentConversation!,
      );

      appTalker.info('AI response received');

      final aiMessage = MessageModel(
        id: _uuid.v4(),
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
        messageType: "response",
      );

      final finalMessages =
          List<MessageModel>.from(state.currentConversation!.messages)
            ..add(aiMessage);

      final updated = state.currentConversation!.copyWith(
        messages: finalMessages,
        title: generateConversationTitle(finalMessages),
        lastUpdatedAt: DateTime.now(),
      );

      await _storageService.saveConversations(updated);
      await _storageService.saveCurrentConversation(updated.id);

      state = state.copyWith(
        currentConversation: updated,
        isLoading: false,
      );
    } catch (e) {
      appTalker.error('Failed to send message', e);

      final errorMsg = MessageModel(
        id: _uuid.v4(),
        text: "Error: $e",
        isUser: false,
        timestamp: DateTime.now(),
        messageType: "error",
      );

      final errorMessages =
          List<MessageModel>.from(state.currentConversation!.messages)
            ..add(errorMsg);

      state = state.copyWith(
        currentConversation: state.currentConversation!.copyWith(
          messages: errorMessages,
          lastUpdatedAt: DateTime.now(),
        ),
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void startNewConversation() {
    final welcomeMessage = MessageModel(
      id: _uuid.v4(),
      text:
          "Hello, i am your personal wellness assistant. How can i help you?",
      isUser: false,
      timestamp: DateTime.now(),
      messageType: "welcome",
    );

    final conversation = ConversationModel(
      id: _uuid.v4(),
      messages: [welcomeMessage],
      title: 'New Chat',
      createdAt: DateTime.now(),
      lastUpdatedAt: DateTime.now(),
      userContent: {},
    );

    state = ChatState(currentConversation: conversation);
  }

  Future<void> clearCurrentChat() async {
    if (state.currentConversation != null) {
      await _storageService.deleteConversation(
        state.currentConversation!.id,
      );
    }

    final welcomeMessage = MessageModel(
      id: _uuid.v4(),
      text:
          "Hello, i am your personal wellness assistant. How can i help you?",
      isUser: false,
      timestamp: DateTime.now(),
      messageType: "welcome",
    );

    final conversation = ConversationModel(
      id: _uuid.v4(),
      messages: [welcomeMessage],
      title: 'New Chat',
      createdAt: DateTime.now(),
      lastUpdatedAt: DateTime.now(),
      userContent: {},
    );

    state = ChatState(currentConversation: conversation);
  }

  void selectConversation(ConversationModel conversation) {
    state = ChatState(currentConversation: conversation);
  }

  String generateConversationTitle(List<MessageModel> messages) {
    if (messages.isEmpty) return "New Health conversation";

    final firstUserMessage = messages.firstWhere(
      (m) => m.isUser,
      orElse: () => messages.first,
    );

    String title = firstUserMessage.text;
    if (title.length > 30) {
      title = "${title.substring(0, 30)} ....";
    }
    return title;
  }
}