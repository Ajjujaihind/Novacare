import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/logger/talker.dart';
import '../models/conversation_model.dart';

part 'storage_services.g.dart';

@riverpod
StorageService storageService(Ref ref) => StorageService();

class StorageService {
  static const String _conversationKey = "health_conversations";
  static const String _currentConversationKey = "current_conversation_id";
  static const String _userProfileKey = "user_profile";
  //load conversation
  Future<List<ConversationModel>> loadConversations() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final conversationJson = prefs.getStringList(_conversationKey) ?? [];

      return conversationJson
          .map((json) => ConversationModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      appTalker.error('StorageService.loadConversations', e);
      return [];
    }
  }

  /// save conversation
  Future<void> saveConversations(ConversationModel conversations) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final conversation = await loadConversations();
      final exitingIndex = conversation.indexWhere(
        (e) => e.id == conversations.id,
      );
      if (exitingIndex != -1) {
        conversation[exitingIndex] = conversations;
      } else {
        conversation.add(conversations);
      }

      final conversationJson = conversation
          .map((conversation) => jsonEncode(conversation.toJson()))
          .toList();
      await prefs.setStringList(_conversationKey, conversationJson);
    } catch (e) {
      appTalker.error('StorageService.saveConversations', e);
    }
  }

  // delete conversation
  Future<void> deleteConversation(String id) async {
    try {
      final conversations = await loadConversations();
      conversations.removeWhere((conversation) => conversation.id == id);
      final conversationJson = conversations.map((e) => jsonEncode(e.toJson())).toList();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_conversationKey, conversationJson);
    } catch (e) {
      appTalker.error('StorageService.deleteConversation', e);
    }
  }

  // clear all conversation
  Future<void> clearAllConversation() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_conversationKey);
      await prefs.remove(_currentConversationKey);
    } catch (e) {
      appTalker.error('StorageService.clearAllConversation', e);
    }
  }

  //get current conversation id
  Future<String?> getCurrentConversationId() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final conversationId = prefs.getString(_currentConversationKey);
      if (conversationId == null) {
        return null;
      }
      return conversationId;
    } catch (e) {
      appTalker.error('StorageService.getCurrentConversationId', e);
      return null;
    }
  }

  //save current conversation id
  Future<void> saveCurrentConversation(String conversationId) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _currentConversationKey,
        jsonEncode(conversationId),
      );
    } catch (e) {
      appTalker.error('StorageService.saveCurrentConversation', e);
    }
  }

  // get user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final userProfileJson = prefs.getString(_userProfileKey);
      if (userProfileJson == null) {
        return null;
      }
      return jsonDecode(userProfileJson);
    } catch (e) {
      appTalker.error('StorageService.getUserProfile', e);
      return null;
    }
  }

  // save user profile
  Future<void> saveUserProfile(Map<String, dynamic> userProfile) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userProfileKey, jsonEncode(userProfile));
    } catch (e) {
      appTalker.error('StorageService.saveUserProfile', e);
    }
  }
}