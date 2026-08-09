import 'package:freezed_annotation/freezed_annotation.dart';

import 'message_model.dart';

part 'conversation_model.freezed.dart';
part 'conversation_model.g.dart';

@freezed
class ConversationModel with _$ConversationModel {
  const factory ConversationModel({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime lastUpdatedAt,
    required List<MessageModel> messages,
    @Default({}) Map<String, dynamic> userContent,
  }) = _ConversationModel;

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationModelFromJson(json);
}