import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

// Service import
import '/services/homestay_service.dart';
// Screen import
import 'user_reqbooking_screen.dart';
import 'reviews_screen.dart';
// Utils import
import '/utils/language_helper.dart';
import '/utils/constants.dart';

class UserUnitDetailScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int? guests;

  const UserUnitDetailScreen({
    super.key,
    required this.room,
    this.checkIn,
    this.checkOut,
    this.guests,
  });

  @override
  State<UserUnitDetailScreen> createState() => _UserUnitDetailScreenState();
}

class _UserUnitDetailScreenState extends State<UserUnitDetailScreen> {
  final HomestayService _homestayService = HomestayService();
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    checkIfFavorite();
  }

  void checkIfFavorite() async {
    final unitDocId = widget.room["docId"];
    if (unitDocId == null) return;
    final result = await _homestayService.isFavorite(unitDocId);
    if (!mounted) return;
    setState(() => isFavorite = result);
  }

  void toggleFavorite() async {
    try {
      final result = await _homestayService.toggleFavorite(room: widget.room);
      if (!mounted) return;
      setState(() => isFavorite = result);
    } catch (e) {
      debugPrint("Toggle favorite failed: $e");
    }
  }

  // Helper to translate facility codes to readable text
  String _translateFacility(String code) {
    switch (code) {
      case "Wifi": return languageLogic.translate('wifi');
      case "Pool": return languageLogic.translate('pool');
      case "TV": return languageLogic.translate('tv');
      case "A/C": return languageLogic.translate('ac');
      case "Gym": return languageLogic.translate('gym');
      case "Karaoke Set": return languageLogic.translate('karaoke_set');
      case "Balcony": return languageLogic.translate('balcony');
      case "Mini Bar": return languageLogic.translate('mini_bar');
      default: return code;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, IconData> facilityIcons = {
      "Wifi": Icons.wifi,
      "Pool": Icons.pool,
      "TV": Icons.tv,
      "A/C": Icons.severe_cold,
      "Gym": Icons.fitness_center,
      "Karaoke Set": Icons.music_note,
      "Balcony": Icons.balcony,
      "Mini Bar": Icons.wine_bar,
    };

    // 1. Wrap with ListenableBuilder
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ImageGallery(images: widget.room["imageThumb"] ?? []),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title and Favorite Header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    widget.room["title"] ?? languageLogic.translate('untitled_unit'), // Localized
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      isFavorite ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: toggleFavorite,
                                  )
                                ],
                              ),

                              // Location
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 20, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      widget.room["floor"] ?? languageLogic.translate('no_location'), // Localized
                                      style: TextStyle(color: Colors.grey[600], height: 1.3),
                                    ),
                                  ),
                                ],
                              ),

                              // Rating
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () {
                                  // Navigate to Reviews Screen
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      // Pass the unit's ID so we load the correct reviews
                                      builder: (_) => ReviewsScreen(unitId: widget.room["docId"]),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      // Display Rating and Review Count
                                      "${widget.room["rating"] ?? "0"}  •  ${widget.room["reviews"] ?? 0} ${languageLogic.translate('reviews')}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                        decoration: TextDecoration.underline, // Add underline to look clickable
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey), // Arrow hint
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Property Facilities
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    languageLogic.translate('property_facilities'), // Localized
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              Wrap(
                                spacing: 20,
                                runSpacing: 12,
                                children: (widget.room["facilities"] as List<dynamic>? ?? [])
                                    .map((f) => _buildFacilityIcon(
                                  facilityIcons[f] ?? Icons.help_outline,
                                  _translateFacility(f), // Use translator helper
                                ))
                                    .toList(),
                              ),

                              const SizedBox(height: 24),

                              // Description
                              Text(
                                languageLogic.translate('description'), // Localized
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),

                              // Stats Row
                              Row(
                                children: [
                                  _buildStatItem(Icons.bed, "${widget.room["bedroom"]}"),
                                  const SizedBox(width: 4),
                                  Text(
                                    languageLogic.translate('bedrooms'), // Localized
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                  const SizedBox(width: 20),
                                  _buildStatItem(Icons.bathtub_outlined, "${widget.room["bath"]}"),
                                  const SizedBox(width: 4),
                                  Text(
                                    languageLogic.translate('bath'), // Localized
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                  const SizedBox(width: 20),
                                  _buildStatItem(Icons.square_foot, "${widget.room["sqroot"]}"),
                                  const SizedBox(width: 4),
                                  const Text("m²", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _ExpandableText(text: widget.room["desc"] ?? ""),
                            ],
                          ),
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),

              // Top Action Buttons
              Positioned(
                top: 50,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCircleIconButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                    _buildCircleIconButton(Icons.share_outlined, () {}),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildBottomBar(context, widget.room),
        );
      },
    );
  }

  // --- Helper Widgets ---
  Widget _buildCircleIconButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildFacilityIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.black54, size: 22),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, Map<String, dynamic> room) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -3)),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageLogic.translate('price_label'), // Localized
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${AppStrings.currencySymbol}${(room['pricePerNight'] as num).toStringAsFixed(0)}",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      languageLogic.translate('per_night'), // Localized "/night"
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              height: 50,
              width: 160,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestBookingScreen(
                        room: room,
                        initialCheckIn: widget.checkIn,
                        initialCheckOut: widget.checkOut,
                        initialGuests: widget.guests,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF457B86),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
                child: Text(
                  languageLogic.translate('book_now'), // Localized
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ExpandableText
class _ExpandableText extends StatefulWidget {
  final String text;

  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final fullText = widget.text.trim();
    if (fullText.isEmpty) return const SizedBox.shrink();

    final int cutoff = (fullText.length / 2).floor();
    final String previewText = fullText.length > 50 ? fullText.substring(0, cutoff) : fullText;
    final bool isLongText = fullText.length > 50;

    final displayText = expanded ? fullText : "$previewText...";

    // Use ListenableBuilder here too so "Read more" translates instantly
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return RichText(
          text: TextSpan(
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              height: 1.5,
            ),
            children: [
              TextSpan(text: isLongText ? displayText : fullText),
              if (isLongText)
                TextSpan(
                  text: expanded
                      ? " ${languageLogic.translate('read_less')}"
                      : " ${languageLogic.translate('read_more')}",
                  style: const TextStyle(
                    color: Color(0xFF457B86),
                    fontWeight: FontWeight.bold,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      setState(() {
                        expanded = !expanded;
                      });
                    },
                ),
            ],
          ),
        );
      },
    );
  }
}

// Image Thumbnail
class _ImageGallery extends StatefulWidget {
  final List images;

  const _ImageGallery({required this.images});

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    if (images.isEmpty) return const SizedBox(height: 350, child: Center(child: Icon(Icons.image_not_supported)));

    return SizedBox(
      height: 350,
      width: double.infinity,
      child: Stack(
        children: [
          Image.network(
            images[selectedIndex],
            width: double.infinity,
            height: 350,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: Colors.grey[300], height: 350),
          ),

          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length.clamp(0, 4),
                    (i) {
                  final bool isMore = (i == 3 && images.length > 4);
                  final int moreCount = images.length - 3;

                  return GestureDetector(
                    onTap: () {
                      if (!isMore) {
                        setState(() => selectedIndex = i);
                      }
                    },
                    child: _thumbnail(
                      images[i],
                      isSelected: selectedIndex == i,
                      isMore: isMore,
                      moreCount: moreCount,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbnail(String url,
      {required bool isSelected, bool isMore = false, int moreCount = 0}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(url, fit: BoxFit.cover),
            if (isMore)
              Container(
                color: Colors.black.withOpacity(0.5),
                alignment: Alignment.center,
                child: Text(
                  "$moreCount+",
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              )
          ],
        ),
      ),
    );
  }
}