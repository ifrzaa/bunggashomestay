import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  static const String _apiKey = 'AIzaSyAFpwVY0MRiAkz5rsWY-fatPQyKbA0twOU';
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  Future<String> sendMessage(String userMessage) async {
    try {
      // 1. PULL LIVE DATA FROM YOUR 'rooms' AND 'units' COLLECTIONS
      final QuerySnapshot roomSnap = await FirebaseFirestore.instance.collection('rooms').get();
      final QuerySnapshot unitSnap = await FirebaseFirestore.instance.collection('units').get();

      // 2. FORMAT THE DATABASE CONTENT INTO TEXT FOR THE AI
      String liveData = "CURRENT HOMESTAY DATABASE:\n";

      for (var doc in roomSnap.docs) {
        final d = doc.data() as Map<String, dynamic>;
        // Matches your 'rooms' fields: name, price, facilities, status
        liveData += "- Room: ${d['name']}, Price: RM${d['price']}, Facilities: ${d['facilities']}, Status: ${d['status']}\n";
      }

      for (var doc in unitSnap.docs) {
        final d = doc.data() as Map<String, dynamic>;
        // Matches your 'units' fields: bedroomType, desc, floor
        liveData += "- Unit Type: ${d['bedroomType']}, Description: ${d['desc']}, Location: ${d['floor']}\n";
      }

      // 3. SEND TO AI WITH ENGLISH INSTRUCTIONS
      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": """
                  You are the AI Booking Assistant for 'Bunggas Homestay'. 
                  You must answer questions ONLY using the database information provided below.
                  
                  $liveData
                  
                  RULES:
                  - If a user asks for the cheapest or lowest price, compare the prices in the list.
                  - If the user asks for facilities, list them (e.g., Aircond, Kitchen, Wifi).
                  - If the information is not in the list, say: "I'm sorry, that information is not available in our system."
                  - Keep your tone professional, friendly, and helpful.
                  
                  USER QUESTION: $userMessage
                  """
                }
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
      print("Error: $e");
      // This is the English version of the error message you asked for
      return "I cannot access the homestay data right now. Please try again in a moment.";
    }
  }
}
