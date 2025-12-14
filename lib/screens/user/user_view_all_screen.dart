import 'package:flutter/material.dart';

// Utils import
import '/utils/unit_mapper.dart';
// Service import
import '/services/homestay_service.dart';
// Screen import
import 'user_unit_details.dart';

class UserViewAllScreen extends StatefulWidget {
  const UserViewAllScreen({super.key});

  @override
  State<UserViewAllScreen> createState() => _UserViewAllScreenState();
}

class _UserViewAllScreenState extends State<UserViewAllScreen> {
  List<Map<String, dynamic>> allUnits = [];
  List<Map<String, dynamic>> filteredUnits = [];
  final HomestayService _homestayService = HomestayService();

  String? selectedSort;
  String? selectedPrice;
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    loadUnits();
  }

  Future<void> loadUnits() async {
    final snapshot = await _homestayService.fetchAllUnits();

    allUnits = snapshot.docs.map(roomFromUnitDoc).toList();

    setState(() {
      filteredUnits = List.from(allUnits);
    });
  }

  // ------------------------------------------------------
  // APPLY FILTERS
  // ------------------------------------------------------
  void applyFilters() {
    List<Map<String, dynamic>> temp = List.from(allUnits);

    // --- CATEGORY FILTER ---
    if (selectedCategory != null) {
      temp = temp
          .where(
              (room) => (room["bedroomType"] ?? "").contains(selectedCategory!))
          .toList();
    }

    // --- SORT FILTER ---
    if (selectedSort != null) {
      if (selectedSort == "Price: Low to High") {
        temp.sort((a, b) =>
            (a["pricePerNight"] ?? 0).compareTo(b["pricePerNight"] ?? 0));
      } else if (selectedSort == "Price: High to Low") {
        temp.sort((a, b) =>
            (b["pricePerNight"] ?? 0).compareTo(a["pricePerNight"] ?? 0));
      } else if (selectedSort == "Rating") {
        temp.sort(
                (a, b) => (b["rating"] ?? 0).compareTo(a["rating"] ?? 0));
      }
    }

    setState(() {
      filteredUnits = temp;
    });
  }

  // ------------------------------------------------------
  // FILTER CHIP LOGIC — SHOW BOTTOM MODAL
  // ------------------------------------------------------
  void openFilterModal(String type) {
    List<String> options = [];

    if (type == "Sort") {
      options = [
        "Price: Low to High",
        "Price: High to Low",
        "Rating",
      ];
    } else if (type == "Categories") {
      options = [
        "Double Standard",
        "Deluxe Twin",
        "Family",
        "Entire Unit",
      ];
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 45,
            height: 5,
            decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12)),
          ),
          const SizedBox(height: 20),
          Text(
            "Select $type",
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 10),
          ...options.map(
                (option) => ListTile(
              title: Text(option),
              onTap: () {
                setState(() {
                  if (type == "Sort") selectedSort = option;
                  if (type == "Categories") selectedCategory = option;
                });

                applyFilters();
                Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon:
          const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Browse our units",
          style:
          TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),

      body: Column(
        children: [
          // FILTER CHIPS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: selectedSort ?? "Sort",
                        icon: Icons.sort,
                        onTap: () => openFilterModal("Sort"),
                      ),

                      const SizedBox(width: 10),

                  _buildFilterChip(
                    label: selectedCategory ?? "Categories",
                    isDropdown: true,
                    onTap: () => openFilterModal("Categories"),
                  ),

                  const SizedBox(width: 10),

                  if (selectedSort != null || selectedCategory != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSort = null;
                          selectedCategory = null;
                          filteredUnits = List.from(allUnits);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.redAccent),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.close, size: 16, color: Colors.red),
                            SizedBox(width: 4),
                            Text(
                              "Clear",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              )
            ),
          ),

          // ROOM LIST
          Expanded(
            child: filteredUnits.isEmpty
                ? const Center(
                child: Text("No rooms match your filters",
                    style: TextStyle(fontSize: 16, color: Colors.grey)))
                : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: filteredUnits.length,
              itemBuilder: (context, index) {
                final room = filteredUnits[index];

                return _roomItem(room);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------
  // FILTER CHIP UI
  // ------------------------------------------------------
  Widget _buildFilterChip({
    required String label,
    bool isDropdown = false,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            if (icon != null)
              Icon(icon, size: 18, color: Colors.black87),
            if (icon != null) const SizedBox(width: 6),

            Text(label,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500)),

            if (isDropdown) ...[
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: Colors.black87),
            ],
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------
  // YOUR SAME ROOM CARD UI
  // ------------------------------------------------------
  Widget _roomItem(Map<String, dynamic> room) {
    final img = room["imageUrl"] ?? "";
    final name = room["title"] ?? "Unnamed Room";
    final floor = room["floor"] ?? "Unknown Floor";
    final price = room["pricePerNight"]?.toString() ?? "0";
    final rating = room["rating"]?.toString() ?? "0";

    return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserUnitDetailScreen(room: room),
            ),
          );
        },
        child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10),
          ],
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              img,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 180,
                color: Colors.grey.shade300,
                child: const Center(child: Icon(Icons.image_not_supported)),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(Icons.place, size: 18, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(floor, style: const TextStyle(color: Colors.grey)),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Text(
                      "RM$price / night",
                      style: const TextStyle(
                          fontSize: 16,
                          color: Colors.teal,
                          fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    Text(rating),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    ));
  }
}
