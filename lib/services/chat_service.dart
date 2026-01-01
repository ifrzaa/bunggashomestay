import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  static const String _apiKey = 'YOUR_OPENAI_API_KEY';
  static const String _endpoint =
      'https://api.openai.com/v1/chat/completions';

  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are a homestay booking assistant. Recommend homestays and help users with bookings."
            },
            {
              "role": "user",
              "content": userMessage
            }
          ],
          "temperature": 0.6
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        return "Sorry, I couldn't process your request.";
      }
    } catch (e) {
      return "Network error. Please try again.";
    }
  }
}
