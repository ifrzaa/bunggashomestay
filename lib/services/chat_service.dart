import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  // 🔐 INSERT YOUR GEMINI API KEY HERE
  static const String _apiKey = 'AIzaSyA0FWIMEtEpF3PCkzfkswkEN-1_t7LS2A0';

  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "contents": [
            {
              "role": "user",
              "parts": [
                {
                  "text":
                      "You are a homestay booking assistant. "
                      "Help users with bookings, pricing, availability, and recommendations.\n\n"
                      "User: $userMessage"
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return data['candidates'][0]['content']['parts'][0]['text']
            .toString();
      } else {
        return "Sorry, I couldn't process your request right now.";
      }
    } catch (e) {
      return "Network error. Please try again later.";
    }
  }
}
