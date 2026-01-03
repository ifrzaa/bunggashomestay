import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/chat_service.dart';

class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final Color _primaryColor = const Color(0xFF007E8F);
  final Color _botBubbleColor = const Color(0xFFF2F4F8);
  final Color _userBubbleColor = const Color(0xFF007E8F);

  final List<Map<String, dynamic>> _messages = [
    {
      'role': 'bot',
      'text': 'Hello! I am ChatFlow. How can I assist you with your homestay today?',
      'time': DateFormat('hh:mm a').format(DateTime.now()),
    }
  ];

  bool _isTyping = false;

  /// Fetches real-time homestay data from Firestore
  Future<String> _fetchSystemContext() async {
    StringBuffer context = StringBuffer();
    DateTime now = DateTime.now();
    String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    try {
      // 1. Fetch all available units
      final unitsSnapshot = await FirebaseFirestore.instance
          .collection('units')
          .orderBy('pricePerNight')
          .get();

      context.writeln("=== AVAILABLE HOMESTAY UNITS ===");
      if (unitsSnapshot.docs.isEmpty) {
        context.writeln("No units currently available.");
      } else {
        for (var doc in unitsSnapshot.docs) {
          final data = doc.data();
          context.writeln("\n--- Unit: ${data['title'] ?? 'Untitled'} ---");
          context.writeln("Unit ID: ${doc.id}");
          context.writeln("Price: RM${data['pricePerNight'] ?? 'N/A'} per night");
          context.writeln("Bedrooms: ${data['bedroom'] ?? 'N/A'}");
          context.writeln("Bathrooms: ${data['bath'] ?? 'N/A'}");
          context.writeln("Bedroom Type: ${data['bedroomType'] ?? 'N/A'}");
          context.writeln("Floor: ${data['floor'] ?? 'N/A'}");
          context.writeln("Size: ${data['sqroot'] ?? 'N/A'} sqft");
          context.writeln("Rating: ${data['rating'] ?? 'Not rated yet'}");
          context.writeln("Description: ${data['desc'] ?? 'No description'}");

          // Handle facilities (could be List or String)
          if (data['facilities'] != null) {
            if (data['facilities'] is List) {
              context.writeln("Facilities: ${(data['facilities'] as List).join(', ')}");
            } else {
              context.writeln("Facilities: ${data['facilities']}");
            }
          }
        }
      }

      // 2. Fetch user's bookings (if logged in)
      if (userId.isNotEmpty) {
        context.writeln("\n\n=== YOUR BOOKINGS ===");
        final bookingsSnapshot = await FirebaseFirestore.instance
            .collection('bookings')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .limit(10)
            .get();

        if (bookingsSnapshot.docs.isEmpty) {
          context.writeln("You have no bookings yet.");
        } else {
          for (var doc in bookingsSnapshot.docs) {
            final data = doc.data();
            final checkIn = (data['checkIn'] as Timestamp?)?.toDate();
            final checkOut = (data['checkOut'] as Timestamp?)?.toDate();

            context.writeln("\n--- Booking ${data['bookingIdDisplay'] ?? doc.id} ---");
            context.writeln("Unit: ${data['unitTitle'] ?? 'N/A'}");
            context.writeln("Status: ${data['status'] ?? 'N/A'}");
            context.writeln("Check-in: ${checkIn != null ? DateFormat('MMM dd, yyyy').format(checkIn) : 'N/A'}");
            context.writeln("Check-out: ${checkOut != null ? DateFormat('MMM dd, yyyy').format(checkOut) : 'N/A'}");
            context.writeln("Guests: ${data['guests'] ?? 'N/A'}");
            context.writeln("Nights: ${data['nights'] ?? 'N/A'}");
            context.writeln("Total Price: RM${data['totalPrice'] ?? 'N/A'}");
            context.writeln("Price per Night: RM${data['pricePerNight'] ?? 'N/A'}");
            context.writeln("Service Fee: RM${data['serviceFee'] ?? 'N/A'}");
          }
        }
      }

      // 3. Fetch general booking statistics
      context.writeln("\n\n=== BOOKING AVAILABILITY ===");
      final activeBookingsSnapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('checkOut', isGreaterThan: Timestamp.fromDate(now))
          .where('status', isEqualTo: 'Approved')
          .get();

      context.writeln("Currently occupied units: ${activeBookingsSnapshot.docs.length}");
      context.writeln("Total units available: ${unitsSnapshot.docs.length}");

      // 4. Add homestay contact information
      context.writeln("\n\n=== HOMESTAY CONTACT INFORMATION ===");
      context.writeln("Email: bunggashomestay@gmail.com");
      context.writeln("Phone: 0123456789");
      context.writeln("Name: Bunggas Homestay");

      // 5. Add context instructions for the AI
      context.writeln("\n\n=== INSTRUCTIONS FOR AI ===");
      context.writeln("- You are a helpful homestay booking assistant for Bunggas Homestay");
      context.writeln("- Answer questions about available units, pricing, facilities, and bookings");
      context.writeln("- Be friendly and professional");
      context.writeln("- If user asks about booking, guide them through the process");
      context.writeln("- Current date: ${DateFormat('MMMM dd, yyyy').format(now)}");
      context.writeln("- User is ${userId.isEmpty ? 'not logged in' : 'logged in'}");
      context.writeln("- When users ask about contacting the host, provide the email and phone number above");
      context.writeln("- You can also mention they can use the in-app messaging system as an alternative");

    } catch (e) {
      context.writeln("\n[ERROR fetching data: $e]");
      context.writeln("Please provide general information based on homestay booking context.");
    }

    return context.toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage([String? presetText]) async {
    final text = presetText ?? _controller.text.trim();
    if (text.isEmpty) return;

    final currentTime = DateFormat('hh:mm a').format(DateTime.now());

    setState(() {
      _messages.add({'role': 'user', 'text': text, 'time': currentTime});
      _isTyping = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      // Fetch live database data
      String systemContext = await _fetchSystemContext();

      // Combine context with user question
      String fullPrompt = """
SYSTEM CONTEXT (Use this data to answer the user's question):

$systemContext

---
USER QUESTION:
$text

---
INSTRUCTIONS:
- Answer based on the system context provided above
- Be concise and helpful
- If information is not available, politely say so
- Format your response in a clear, readable way
- Don't mention "system context" or technical details to the user
""";

      final reply = await _chatService.sendMessage(fullPrompt);

      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({
            'role': 'bot',
            'text': reply,
            'time': DateFormat('hh:mm a').format(DateTime.now())
          });
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({
            'role': 'bot',
            'text': "I'm having trouble accessing the homestay database right now. Please try again in a moment.",
            'time': DateFormat('hh:mm a').format(DateTime.now())
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _primaryColor,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          itemCount: _messages.length + (_isTyping ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (_isTyping && index == _messages.length) {
                              return _buildTypingIndicator();
                            }
                            final msg = _messages[index];
                            return _buildMessageBubble(msg);
                          },
                        ),
                      ),
                      _buildSuggestionChips(),
                      _buildInputArea(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _primaryColor,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("ChatFlow AI", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              Text("Online", style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChips() {
    final suggestions = ["Show available units", "My bookings", "Pricing info", "Amenities"];

    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 5),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return ActionChip(
            elevation: 0,
            backgroundColor: _primaryColor.withOpacity(0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: _primaryColor.withOpacity(0.1)),
            ),
            label: Text(
              suggestions[index],
              style: TextStyle(color: _primaryColor, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            onPressed: () => _sendMessage(suggestions[index]),
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    final bool isUser = msg['role'] == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? _userBubbleColor : _botBubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isUser ? const Radius.circular(20) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isUser
                ? Text(msg['text'], style: const TextStyle(color: Colors.white, fontSize: 15))
                : SelectableText(
              msg['text'],
              style: const TextStyle(color: Colors.black87, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  msg['time'],
                  style: TextStyle(
                    fontSize: 10,
                    color: isUser ? Colors.white70 : Colors.grey[500],
                  ),
                ),
                if (isUser) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.done_all, color: Colors.white70, size: 12),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _botBubbleColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dot(0),
            const SizedBox(width: 4),
            _dot(1),
            const SizedBox(width: 4),
            _dot(2),
          ],
        ),
      ),
    );
  }

  Widget _dot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        double offset = (value + index * 0.3) % 1;
        if (offset > 0.5) offset = 1 - offset;

        return Transform.translate(
          offset: Offset(0, -offset * 10),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {},
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -4),
            blurRadius: 10,
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => _sendMessage(),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _primaryColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}