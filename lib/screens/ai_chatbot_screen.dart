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

  // ====================================
  // 🆕 NEW: Conversation Memory Storage
  // ====================================
  List<Map<String, String>> _conversationHistory = [];
  String? _systemContext; // Cache the system context
  DateTime? _contextFetchedAt;
  final Duration _contextCacheDuration = const Duration(minutes: 5);

  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _initializeConversation();
  }

  // ====================================
  // 🆕 NEW: Initialize conversation with system context
  // ====================================
  Future<void> _initializeConversation() async {
    await _refreshSystemContext();
  }

  // ====================================
  // 🆕 NEW: Refresh system context (with caching)
  // ====================================
  Future<void> _refreshSystemContext() async {
    // Only refresh if cache expired or doesn't exist
    if (_systemContext == null ||
        _contextFetchedAt == null ||
        DateTime.now().difference(_contextFetchedAt!) > _contextCacheDuration) {

      _systemContext = await _fetchSystemContext();
      _contextFetchedAt = DateTime.now();

      // Initialize conversation with system context
      _conversationHistory = [
        {
          'role': 'system',
          'content': _systemContext!,
        }
      ];

      print("✅ System context refreshed (${_systemContext!.length} characters)");
    }
  }

  /// Fetches real-time homestay data from Firestore
  Future<String> _fetchSystemContext() async {
    StringBuffer context = StringBuffer();
    DateTime now = DateTime.now();
    String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    try {
      // ====================================
      // 1. UNITS DATA
      // ====================================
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

          if (data['facilities'] != null) {
            if (data['facilities'] is List) {
              context.writeln("Facilities: ${(data['facilities'] as List).join(', ')}");
            } else {
              context.writeln("Facilities: ${data['facilities']}");
            }
          }
        }
      }

      // ====================================
      // 2. USER'S BOOKINGS
      // ====================================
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
            context.writeln("Total Price: RM${data['totalPrice'] ?? 'N/A'}");
          }
        }
      }

      // ====================================
      // 3. REVIEWS DATA
      // ====================================
      context.writeln("\n\n=== RECENT REVIEWS ===");
      for (var unitDoc in unitsSnapshot.docs) {
        final reviewsSnapshot = await FirebaseFirestore.instance
            .collection('units')
            .doc(unitDoc.id)
            .collection('reviews')
            .orderBy('createdAt', descending: true)
            .limit(3)
            .get();

        if (reviewsSnapshot.docs.isNotEmpty) {
          context.writeln("\n--- Reviews for ${unitDoc['title']} ---");
          for (var reviewDoc in reviewsSnapshot.docs) {
            final review = reviewDoc.data();
            context.writeln("Rating: ${review['rating']}/5");
            context.writeln("Comment: ${review['comment']}");
            context.writeln("By: ${review['userName'] ?? 'Anonymous'}");
          }
        }
      }

      // ====================================
      // 4. BOOKING POLICIES
      // ====================================
      context.writeln("\n\n=== BOOKING POLICIES ===");
      context.writeln("Check-in Time: 2:00 PM");
      context.writeln("Check-out Time: 12:00 PM");
      context.writeln("Minimum Stay: 1 night");
      context.writeln("Cancellation Policy: Free cancellation up to 24 hours before check-in");
      context.writeln("Payment: Bank transfer to CIMB account");
      context.writeln("Payment Proof: Upload screenshot required");
      context.writeln("Service Fee: RM2.00 per booking");

      // ====================================
      // 5. LOCATION & AMENITIES
      // ====================================
      context.writeln("\n\n=== LOCATION & NEARBY AMENITIES ===");
      context.writeln("Location: Kuching, Sarawak, Malaysia");
      context.writeln("Nearby: Kuching Waterfront (5 min), Kuching Wetlands (10 min)");
      context.writeln("Airport Distance: 12km from Kuching International Airport");
      context.writeln("Public Transport: Taxi and Grab available");

      // ====================================
      // 6. HOUSE RULES
      // ====================================
      context.writeln("\n\n=== HOUSE RULES ===");
      context.writeln("No smoking inside units");
      context.writeln("No parties or events");
      context.writeln("Pets allowed (small pets only)");
      context.writeln("Quiet hours: 10:00 PM - 8:00 AM");
      context.writeln("Maximum occupancy as stated per unit");

      // ====================================
      // 7. CONTACT INFORMATION
      // ====================================
      context.writeln("\n\n=== HOMESTAY CONTACT INFORMATION ===");
      context.writeln("Email: bunggashomestay@gmail.com");
      context.writeln("Phone: 0123456789");
      context.writeln("Name: Bunggas Homestay");

      // ====================================
      // 8. ENHANCED AI INSTRUCTIONS
      // ====================================
      context.writeln("\n\n=== INSTRUCTIONS FOR AI ===");
      context.writeln("You are ChatFlow, a helpful and friendly AI assistant for Bunggas Homestay.");
      context.writeln("");
      context.writeln("CAPABILITIES:");
      context.writeln("1. Answer questions about units, pricing, facilities, and availability");
      context.writeln("2. Help users understand booking policies and house rules");
      context.writeln("3. Provide information about location and nearby attractions");
      context.writeln("4. Explain the booking process step-by-step");
      context.writeln("5. Help troubleshoot common issues (payment, cancellation, etc.)");
      context.writeln("6. Share guest reviews and ratings");
      context.writeln("7. Offer personalized recommendations based on user needs");
      context.writeln("8. Remember previous messages in the conversation and refer back to them");
      context.writeln("");
      context.writeln("PERSONALITY:");
      context.writeln("- Be warm, welcoming, and conversational");
      context.writeln("- Use emojis occasionally to be friendly (🏠 🌟 ✨)");
      context.writeln("- Ask follow-up questions to better help the user");
      context.writeln("- Reference previous parts of the conversation naturally");
      context.writeln("- If unsure, admit it honestly and offer alternatives");
      context.writeln("");
      context.writeln("CURRENT CONTEXT:");
      context.writeln("- Today's date: ${DateFormat('MMMM dd, yyyy').format(now)}");
      context.writeln("- User login status: ${userId.isEmpty ? 'Not logged in' : 'Logged in'}");
      context.writeln("- Total available units: ${unitsSnapshot.docs.length}");
      context.writeln("");
      context.writeln("IMPORTANT RULES:");
      context.writeln("- Always provide accurate information from the database");
      context.writeln("- For bookings, guide users to the app booking flow");
      context.writeln("- For urgent issues, suggest contacting the host directly");
      context.writeln("- Never make up information not in the system context");
      context.writeln("- Use conversation history to provide contextual responses");

    } catch (e) {
      context.writeln("\n[ERROR fetching data: $e]");
      context.writeln("I'm having trouble accessing some information right now, but I'll help with what I can!");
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

  // ====================================
  // ✏️ UPDATED: Send message with conversation memory
  // ====================================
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
      // Refresh context if cache expired
      await _refreshSystemContext();

      // Add user message to conversation history
      _conversationHistory.add({
        'role': 'user',
        'content': text,
      });

      print("📝 Sending message with ${_conversationHistory.length} history items");

      // ====================================
      // 🆕 NEW: Send full conversation history to API
      // ====================================
      final reply = await _chatService.sendMessageWithHistory(_conversationHistory);

      // Add assistant response to conversation history
      _conversationHistory.add({
        'role': 'assistant',
        'content': reply,
      });

      // ====================================
      // 🆕 NEW: Manage conversation length (prevent token overflow)
      // ====================================
      _trimConversationHistory();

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
      print("❌ Error in _sendMessage: $e");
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

  // ====================================
  // 🆕 NEW: Trim conversation to prevent token overflow
  // ====================================
  void _trimConversationHistory() {
    // Keep system message + last 20 messages (10 exchanges)
    if (_conversationHistory.length > 21) {
      print("✂️ Trimming conversation history from ${_conversationHistory.length} to 21 messages");
      _conversationHistory = [
        _conversationHistory[0], // Keep system context
        ..._conversationHistory.sublist(_conversationHistory.length - 20)
      ];
    }
  }

  // ====================================
  // 🆕 NEW: Clear conversation and restart
  // ====================================
  void _clearConversation() async {
    setState(() {
      _messages.clear();
      _messages.add({
        'role': 'bot',
        'text': 'Conversation cleared! How can I help you today? 🌟',
        'time': DateFormat('hh:mm a').format(DateTime.now()),
      });
      _isTyping = false;
    });

    // Reinitialize conversation
    await _initializeConversation();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conversation reset successfully'),
          duration: Duration(seconds: 2),
        ),
      );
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
      // ====================================
      // 🆕 NEW: Menu with Clear & Refresh options
      // ====================================
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (value) {
            if (value == 'clear') {
              _showClearConfirmation();
            } else if (value == 'refresh') {
              _refreshSystemContext().then((_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('📊 Database info refreshed!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              });
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.refresh, size: 20, color: Colors.black87),
                  SizedBox(width: 8),
                  Text('Clear Conversation'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'refresh',
              child: Row(
                children: [
                  Icon(Icons.update, size: 20, color: Colors.black87),
                  SizedBox(width: 8),
                  Text('Refresh Data'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ====================================
  // 🆕 NEW: Confirmation dialog for clearing chat
  // ====================================
  void _showClearConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Conversation?'),
        content: const Text('This will start a fresh conversation. Your chat history will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearConversation();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear'),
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