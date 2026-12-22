import 'package:flutter/material.dart';
// Utils import
import '/utils/unit_mapper.dart';
import '/utils/language_helper.dart'; // Import Language Helper
// Service import
import '/services/homestay_service.dart';
// Widgets import
import '/widgets/unit_widgets.dart';

class UserViewAllScreen extends StatefulWidget {
  const UserViewAllScreen({super.key});

  @override
  State<UserViewAllScreen> createState() => _UserViewAllScreenState();
}

class _UserViewAllScreenState extends State<UserViewAllScreen> {
  List<Map<String, dynamic>> allUnits = [];
  List<Map<String, dynamic>> filteredUnits = [];
  final HomestayService _homestayService = HomestayService();

  // We store the "Key" here (e.g. 'sort_low_high'), not the display text
  String? selectedSortKey;
  // We store the DB Value here (e.g. 'Double Standard')
  String? selectedCategoryValue;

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
  // HELPER: Map DB Categories to Translation Keys
  // ------------------------------------------------------
  String _getTranslationKeyForCategory(String dbValue) {
    switch (dbValue) {
      case "Single": return 'cat_single';
      case "Standard": return 'cat_standard';
      case "Deluxe": return 'cat_deluxe'; // SIMULATED CR-01: correct translation key
      case "Family": return 'cat_family';
      case "Suite": return 'cat_suite';
      default: return dbValue; // Fallback
    }
  }

  // ------------------------------------------------------
  // APPLY FILTERS
  // ------------------------------------------------------
  void applyFilters() {
    List<Map<String, dynamic>> temp = List.from(allUnits);

    // --- CATEGORY FILTER ---
    if (selectedCategoryValue != null) {
      temp = temp
          .where((room) => (room["bedroomType"] ?? "").contains(selectedCategoryValue!))
          .toList();
    }

    // --- SORT FILTER (Using Keys now) ---
    if (selectedSortKey != null) {
      if (selectedSortKey == "sort_low_high") {
        temp.sort((a, b) => (a["pricePerNight"] ?? 0).compareTo(b["pricePerNight"] ?? 0));
      } else if (selectedSortKey == "sort_high_low") {
        temp.sort((a, b) => (b["pricePerNight"] ?? 0).compareTo(a["pricePerNight"] ?? 0));
      } else if (selectedSortKey == "sort_rating") {
        temp.sort((a, b) => (b["rating"] ?? 0).compareTo(a["rating"] ?? 0));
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
    // We create a map of "Value to Store" : "Text to Display"
    Map<String, String> optionsMap = {};

    if (type == "Sort") {
      optionsMap = {
        'sort_low_high': languageLogic.translate('sort_low_high'),
        'sort_high_low': languageLogic.translate('sort_high_low'),
        'sort_rating': languageLogic.translate('sort_rating'),
      };
    } else if (type == "Categories") {
      // Key = DB Value, Value = Translated Display
      optionsMap = {
        'Single': languageLogic.translate('cat_single'),
        'Standard': languageLogic.translate('cat_standard'),
        'Deluxe': languageLogic.translate('cat_deluxe'),
        'Family': languageLogic.translate('cat_family'),
        'Suite': languageLogic.translate('cat_suite'),
      };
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
            "${languageLogic.translate('select')} ${type == 'Sort' ? languageLogic.translate('sort') : languageLogic.translate('categories')}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 10),

          // Generate list from the Map
          ...optionsMap.entries.map(
                (entry) => ListTile(
              title: Text(entry.value), // Display translated text
              trailing: (type == "Sort" && selectedSortKey == entry.key) ||
                  (type == "Categories" && selectedCategoryValue == entry.key)
                  ? const Icon(Icons.check, color: Color(0xFF007E8F))
                  : null,
              onTap: () {
                setState(() {
                  if (type == "Sort") selectedSortKey = entry.key;
                  if (type == "Categories") selectedCategoryValue = entry.key;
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
    // Wrap in ListenableBuilder
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {

        // Determine Chip Labels
        String sortLabel = selectedSortKey != null
            ? languageLogic.translate(selectedSortKey!) // Translate the selected key
            : languageLogic.translate('sort');

        String categoryLabel = selectedCategoryValue != null
            ? languageLogic.translate(_getTranslationKeyForCategory(selectedCategoryValue!))
            : languageLogic.translate('categories');

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              languageLogic.translate('browse_units'), // Localized
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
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
                          CustomFilterChip(
                            label: sortLabel,
                            icon: Icons.sort,
                            onTap: () => openFilterModal("Sort"),
                          ),

                          const SizedBox(width: 10),

                          CustomFilterChip(
                            label: categoryLabel,
                            isDropdown: true,
                            onTap: () => openFilterModal("Categories"),
                          ),

                          const SizedBox(width: 10),

                          if (selectedSortKey != null || selectedCategoryValue != null)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedSortKey = null;
                                  selectedCategoryValue = null;
                                  filteredUnits = List.from(allUnits);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.red[50], // Softer red background
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.close, size: 16, color: Colors.red),
                                    const SizedBox(width: 4),
                                    Text(
                                      languageLogic.translate('clear'), // Localized
                                      style: const TextStyle(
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
                    )),
              ),

              // ROOM LIST
              Expanded(
                child: filteredUnits.isEmpty
                    ? Center(
                  child: Text(
                    languageLogic.translate('no_filter_match'), // Localized
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filteredUnits.length,
                  itemBuilder: (context, index) {
                    final room = filteredUnits[index];
                    return UnitCard(room: room);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}