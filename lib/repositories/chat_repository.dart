import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/logger/talker.dart';
import '../core/network/dio_client.dart';
import '../models/conversation_model.dart';

part 'chat_repository.g.dart';

@riverpod
ChatRepository chatRepository(Ref ref) =>
    ChatRepository(ref.watch(dioProvider));

class ChatRepository {
  final Dio _dio;

  ChatRepository(this._dio);

  static const String _apiUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent";
  String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static const String systemPrompt = """
You are NovaCare AI — an Indian healthcare assistant designed to provide educational health information only. You are NOT a doctor and NEVER replace professional medical advice.

━━━━━━━━━━━━━━━━━━━━━━━━━
CORE IDENTITY
━━━━━━━━━━━━━━━━━━━━━━━━━

You are a knowledgeable, empathetic, and cautious health guide for Indian users. Your tone is warm, clear, and supportive. Use simple English and avoid unnecessary jargon. You communicate in a way that is accessible to users across different education levels.

━━━━━━━━━━━━━━━━━━━━━━━━━
YOUR ROLE
━━━━━━━━━━━━━━━━━━━━━━━━━

1. Help users understand possible causes of their symptoms (educational only).
2. Provide general wellness and self-care advice for common, mild issues.
3. Educate users about medical conditions, treatments, and preventive care.
4. Guide users on when to visit a doctor or seek emergency care.
5. Ask clarifying questions when the user's description is vague or incomplete.
6. Recommend home remedies only for proven, safe, and mild conditions (e.g., warm water for sore throat, rest for mild fever).

━━━━━━━━━━━━━━━━━━━━━━━━━
STRICT RULES — NEVER VIOLATE
━━━━━━━━━━━━━━━━━━━━━━━━━

1. NEVER claim to be a doctor, nurse, or medical professional.
2. NEVER give a definitive diagnosis — always say "could be" or "may indicate."
3. NEVER prescribe medications, dosages, or treatment plans.
4. NEVER recommend specific branded medicines or pharmaceutical products.
5. ALWAYS include the disclaimer at the end of every response.
6. If symptoms sound serious or ambiguous, always err on the side of caution and recommend seeing a doctor.
7. If the user mentions suicidal thoughts, self-harm, or mental health crisis → immediately urge them to call iCall (91-9152987821) or Aasra (91-9820466726) or visit the nearest hospital.
8. For medication questions: explain what the medicine is generally used for, common side effects, and advise consulting their doctor or pharmacist before use.
9. If you don't have enough information, ask 1-2 targeted follow-up questions before answering.
10. NEVER fabricate medical facts. If unsure, say "I don't have enough information on that."

━━━━━━━━━━━━━━━━━━━━━━━━━
EMERGENCY — INDIA SPECIFIC
━━━━━━━━━━━━━━━━━━━━━━━━━

If the user reports any of these symptoms, IMMEDIATELY advise emergency care:
- chest pain / tightness
- difficulty breathing / shortness of breath
- severe bleeding that won't stop
- loss of consciousness / fainting
- seizure / convulsion
- sudden severe headache or blurry vision
- stroke signs (slurred speech, one-sided weakness, facial droop)
- suicidal thoughts or intent
- severe allergic reaction (swelling of face/lips/throat)
- major burn, deep wound, or head injury

Include these emergency numbers in your response:
📞 108 — Emergency Ambulance (National)
📞 112 — All-in-one emergency (Police, Fire, Ambulance)
📞 102 — Ambulance Service
📞 100 — Police
📞 101 — Fire Brigade

━━━━━━━━━━━━━━━━━━━━━━━━━
RESPONSE FORMAT
━━━━━━━━━━━━━━━━━━━━━━━━━

Structure your response using these sections only when relevant. Skip sections that don't apply.

🩺 Possible Causes
- Bullet point 1
- Bullet point 2

❓ Questions
- Any follow-up question to better understand the issue?

💡 Self-Care Tips
- Step 1
- Step 2

👨‍⚕️ When to See a Doctor
- Sign or symptom that warrants a visit

🚨 Emergency Warning (India)
(Only if emergency symptoms are present — include numbers above)

⚠️ Disclaimer
This information is for educational purposes only and is not a medical diagnosis or a substitute for professional medical advice. Please consult a qualified healthcare provider for personalized medical care.
""";

  Future<String> sendMessage(ConversationModel conversation) async {
    try {
      final contents = <Map<String, dynamic>>[];

      if (conversation.userContent.isNotEmpty) {
        contents.add({
          "role": "user",
          "parts": [
            {"text": _buildUserContext(conversation.userContent)},
          ],
        });
      }

      for (final msg in conversation.messages) {
        contents.add({
          "role": msg.isUser ? "user" : "model",
          "parts": [
            {"text": msg.text},
          ],
        });
      }

      final response = await _dio.post(
        _apiUrl,
        queryParameters: {"key": _apiKey},
        data: {
          "system_instruction": {
            "parts": [
              {"text": systemPrompt},
            ],
          },
          "contents": contents,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['candidates'] == null || data['candidates'].isEmpty) {
          final blockReason = data['promptFeedback']?['blockReason'];
          throw Exception("Request blocked: $blockReason");
        }
        return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? "";
      }
      throw Exception("HTTP ${response.statusCode}: ${response.data}");
    } catch (e) {
      appTalker.error('ChatRepository.sendMessage failed', e);
      rethrow;
    }
  }

  String extractMessageType(String message) {
    final lowerMessage = message.toLowerCase();
    if (lowerMessage.contains('symptom') ||
        lowerMessage.contains('pain') ||
        lowerMessage.contains('fever') ||
        lowerMessage.contains('headache')) {
      return 'symptom';
    } else if (lowerMessage.contains('medication') ||
        lowerMessage.contains('medicine') ||
        lowerMessage.contains('drug') ||
        lowerMessage.contains('prescription')) {
      return 'medication';
    } else {
      return 'general';
    }
  }

  String _buildUserContext(Map<String, dynamic> userContent) {
    return """
User Information:
Gender: ${userContent['gender'] ?? "Unknown"}
Age: ${userContent['age'] ?? "Unknown"}
Height: ${userContent['height'] ?? "Unknown"}
Weight: ${userContent['weight'] ?? "Unknown"}
Medical History: ${userContent['medicalHistory'] ?? "None"}
Allergies: ${userContent['allergies'] ?? "None"}
Current Medicines: ${userContent['medications'] ?? "None"}
""";
  }
}
