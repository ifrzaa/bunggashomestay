import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  // CHANGED: Switched to gemini-1.5-flash for better free-tier stability
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  // ====================================
  // Single message method (for backwards compatibility)
  // ====================================
  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": userMessage}
              ]
            }
          ]
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data['candidates'][0]['content']['parts'][0]['text'].toString().trim();
      } else {
        return "System Error: ${data['error']['message']}";
      }
    } catch (e) {
      print("Error in sendMessage: $e");
      return "I cannot access the homestay data right now. Please try again in a moment.";
    }
  }

  // ====================================
  // NEW: Send with full conversation history
  // ====================================
  Future<String> sendMessageWithHistory(List<Map<String, String>> conversationHistory) async {
    try {
      print("Sending request with ${conversationHistory.length} messages in history");

      // Convert conversation history to Gemini API format
      List<Map<String, dynamic>> contents = _convertToGeminiFormat(conversationHistory);

      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": contents,
          "generationConfig": {
            "temperature": 0.7,
            "topK": 40,
            "topP": 0.95,
            "maxOutputTokens": 2048,
          }
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        String reply = data['candidates'][0]['content']['parts'][0]['text'].toString().trim();
        print("✅ Received response (${reply.length} characters)");
        return reply;
      } else {
        print("API Error: ${data['error']}");
        return "System Error: ${data['error']['message']}";
      }
    } catch (e) {
      print("Error in sendMessageWithHistory: $e");
      return "I'm having trouble processing your request right now. Please try again in a moment.";
    }
  }

  // ====================================
  // HELPER: Convert conversation to Gemini format
  // ====================================
  List<Map<String, dynamic>> _convertToGeminiFormat(List<Map<String, String>> history) {
    List<Map<String, dynamic>> geminiContents = [];

    for (var message in history) {
      String role = message['role']!;
      String content = message['content']!;

      // Gemini API uses 'user' and 'model' roles
      if (role == 'system') {
        // System message: Send as special user message + acknowledgment
        geminiContents.add({
          "role": "user",
          "parts": [
            {"text": "SYSTEM INSTRUCTIONS AND CONTEXT:\n\n$content\n\nPlease acknowledge you understand this context and are ready to help."}
          ]
        });
        geminiContents.add({
          "role": "model",
          "parts": [
            {"text": "I understand! I'm ChatFlow, your homestay assistant for Bunggas Homestay. I have access to all current information about available units, bookings, pricing, policies, reviews, and more. I'll remember our conversation and provide helpful, personalized responses. How can I assist you today? 🏠✨"}
          ]
        });
      } else if (role == 'user') {
        geminiContents.add({
          "role": "user",
          "parts": [
            {"text": content}
          ]
        });
      } else if (role == 'assistant') {
        geminiContents.add({
          "role": "model",
          "parts": [
            {"text": content}
          ]
        });
      }
    }

    return geminiContents;
  }

  // ====================================
  // OPTIONAL: Get conversation summary
  // ====================================
  Future<String> summarizeConversation(List<Map<String, String>> history) async {
    try {
      // Extract only user and assistant messages (skip system)
      var messageHistory = history
          .where((msg) => msg['role'] == 'user' || msg['role'] == 'assistant')
          .map((msg) => "${msg['role']}: ${msg['content']}")
          .join("\n\n");

      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": """
Please provide a brief 2-3 sentence summary of this conversation:

$messageHistory

Summary:"""
                }
              ]
            }
          ]
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data['candidates'][0]['content']['parts'][0]['text'].toString().trim();
      }
      return "Unable to generate summary";
    } catch (e) {
      print("Error summarizing conversation: $e");
      return "Summary unavailable";
    }
  }

  // ====================================
  // UTILITY: Count conversation tokens (estimate)
  // ====================================
  int estimateTokenCount(List<Map<String, String>> history) {
    // Rough estimate: ~4 characters per token
    int totalChars = 0;
    for (var message in history) {
      totalChars += message['content']?.length ?? 0;
    }
    return (totalChars / 4).ceil();
  }
}