import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/logger/talker.dart';
import '../models/conversation_model.dart';
import '../services/storage_services.dart';

part 'conversations_notifier.freezed.dart';
part 'conversations_notifier.g.dart';

@freezed
class ConversationsState with _$ConversationsState {
  const factory ConversationsState({
    @Default([]) List<ConversationModel> conversations,
    @Default(true) bool isLoading,
    String? error,
  }) = _ConversationsState;
}

@riverpod
class ConversationsNotifier extends _$ConversationsNotifier {
  late final StorageService _storageService;

  @override
  ConversationsState build() {
    _storageService = ref.watch(storageServiceProvider);
    loadConversations();
    return const ConversationsState();
  }

  Future<void> loadConversations() async {
    try {
      final conversations = await _storageService.loadConversations();
      conversations.sort((a, b) => b.lastUpdatedAt.compareTo(a.lastUpdatedAt));
      state = ConversationsState(
        conversations: conversations,
        isLoading: false,
      );
    } catch (e) {
      appTalker.error('Failed to load conversations', e);
      state = ConversationsState(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteConversation(String id) async {
    try {
      await _storageService.deleteConversation(id);
      final updated =
          state.conversations.where((c) => c.id != id).toList();
      state = state.copyWith(conversations: updated);
    } catch (e) {
      appTalker.error('Failed to delete conversation', e);
      state = state.copyWith(error: e.toString());
    }
  }
}