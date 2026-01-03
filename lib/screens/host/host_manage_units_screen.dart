import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class HostManageUnitsScreen extends StatefulWidget {
  const HostManageUnitsScreen({super.key});
  @override
  State<HostManageUnitsScreen> createState() => _HostManageUnitsScreenState();
}

class _HostManageUnitsScreenState extends State<HostManageUnitsScreen> {
  final Color primaryTeal = const Color(0xFF007E8F);

  Future<void> _deleteUnit(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Unit"),
        content: const Text("Are you sure you want to delete this unit?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        await FirebaseFirestore.instance.collection('units').doc(docId).delete();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Unit deleted successfully"), backgroundColor: Colors.black87),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _showAddRoomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => const AddUnitForm(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text("Please login")));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("My Units", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: primaryTeal,
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: _showAddRoomSheet,
              ),
            ),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('units')
              .where('hostId', isEqualTo: user.uid)
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No units found."));

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var doc = snapshot.data!.docs[index];
                var d = doc.data() as Map<String, dynamic>;

                List<dynamic> facilities = d['facilities'] ?? [];
                String facString = facilities.join(", ");

                return _buildUnitCard(
                    doc.id,
                    d['title'] ?? "Untitled",
                    d['floor'] ?? "Unknown Floor",
                    "RM${d['pricePerNight'] ?? 0}",
                    facString,
                    d['imageUrl'] ?? "",
                    d['rating']?.toString() ?? "New"
                );
              },
            );
          }),
    );
  }

  Widget _buildUnitCard(String docId, String title, String floor, String price, String facilities, String imgUrl, String rating) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: imgUrl.isNotEmpty
                    ? Image.network(imgUrl, height: 200, width: double.infinity, fit: BoxFit.cover)
                    : Container(height: 200, width: double.infinity, color: Colors.grey[200], child: const Icon(Icons.image, size: 50)),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => _deleteUnit(docId),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                  ),
                ),
              ),
              Positioned(
                bottom: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.orange.shade400, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Text(rating, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    const Icon(Icons.star, color: Colors.white, size: 12)
                  ]),
                ),
              ),
              Positioned(
                bottom: 10, left: 10,
                child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(floor, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(facilities, style: const TextStyle(color: Colors.black54, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// UPDATED ADD FORM: SUPPORTS MULTI-IMAGE UPLOAD
// ---------------------------------------------------------
class AddUnitForm extends StatefulWidget {
  const AddUnitForm({super.key});
  @override
  State<AddUnitForm> createState() => _AddUnitFormState();
}

class _AddUnitFormState extends State<AddUnitForm> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _sqrootController = TextEditingController();
  final TextEditingController _bedroomCountController = TextEditingController();
  final TextEditingController _bedroomTypeController = TextEditingController();
  final TextEditingController _bathController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  // Changed to List<File> for multiple images
  List<File> _selectedImages = [];
  bool _isSaving = false;

  final List<String> _facilitiesList = ["A/C", "TV", "Wifi", "Karaoke Set", "Pool", "Mini Bar", "Balcony", "Gym"];
  final List<String> _selectedFacilities = [];

  // Updated to pickMultiImage
  Future<void> _pickImages() async {
    final List<XFile> images = await ImagePicker().pickMultiImage(imageQuality: 70, maxWidth: 1000);

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((x) => File(x.path)).toList());
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _handleSave() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_selectedImages.isEmpty || _titleController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select at least one image, title, and price.")));
      return;
    }

    setState(() => _isSaving = true);
    try {
      List<String> downloadUrls = [];

      // 1. Loop through all selected images and upload them
      for (var imgFile in _selectedImages) {
        String fileName = "${DateTime.now().millisecondsSinceEpoch}_${downloadUrls.length}";
        Reference ref = FirebaseStorage.instance.ref().child('units/$fileName');

        await ref.putFile(imgFile);
        String url = await ref.getDownloadURL();
        downloadUrls.add(url);
      }

      // 2. Save to Firestore
      await FirebaseFirestore.instance.collection('units').add({
        'id': '',
        'hostId': user.uid,
        'ownerId': user.uid,

        'title': _titleController.text,
        'desc': _descController.text,
        'floor': _floorController.text,
        'bedroomType': _bedroomTypeController.text,

        // The first uploaded image becomes the main 'imageUrl'
        'imageUrl': downloadUrls.first,

        // All images are stored in 'imageThumb' array for galleries
        'imageThumb': downloadUrls,

        'pricePerNight': double.tryParse(_priceController.text) ?? 0.0,
        'bedroom': int.tryParse(_bedroomCountController.text) ?? 1,
        'bath': int.tryParse(_bathController.text) ?? 1,
        'sqroot': int.tryParse(_sqrootController.text) ?? 0,
        'rating': 0.0,
        'facilities': _selectedFacilities,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Unit added successfully!"), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 20, right: 20, top: 15, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            const Text("Add New Unit", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // --- UPDATED IMAGE PICKER UI ---
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedImages.length + 1, // +1 for the "Add" button
                itemBuilder: (context, index) {
                  // The first item is the "Add" button
                  if (index == 0) {
                    return GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2FBFC),
                          border: Border.all(color: const Color(0xFF007E8F)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_photo_alternate, color: Color(0xFF007E8F)),
                            const SizedBox(height: 4),
                            Text(_selectedImages.isEmpty ? "Add Photos" : "Add More",
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: Color(0xFF007E8F), fontWeight: FontWeight.bold)
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Display Selected Images
                  final imgIndex = index - 1;
                  return Stack(
                    children: [
                      Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: FileImage(_selectedImages[imgIndex]),
                            fit: BoxFit.cover,
                          ),
                          border: imgIndex == 0 ? Border.all(color: Colors.orange, width: 3) : null, // Main Image Highlight
                        ),
                      ),
                      // 'Main' Tag for first image
                      if (imgIndex == 0)
                        Positioned(
                          bottom: 0, left: 0, right: 10,
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            decoration: const BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(9))
                            ),
                            child: const Text("MAIN", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      // Remove Button
                      Positioned(
                        top: 2, right: 12,
                        child: GestureDetector(
                          onTap: () => _removeImage(imgIndex),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 16, color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // -------------------------------

            _input("Unit Title", _titleController, "e.g. Sunset Homestay"),
            Row(
              children: [
                Expanded(child: _input("Price (RM)", _priceController, "150", kb: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: _input("Size (sqft)", _sqrootController, "800", kb: TextInputType.number)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _input("Bedrooms", _bedroomCountController, "2", kb: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: _input("Baths", _bathController, "1", kb: TextInputType.number)),
              ],
            ),
            _input("Bedroom Type", _bedroomTypeController, "e.g. 1 Queen, 2 Single"),
            _input("Floor Level", _floorController, "e.g. 1st Floor / Ground"),

            const SizedBox(height: 15),
            const Text("Facilities", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _facilitiesList.map((f) {
                bool isSelected = _selectedFacilities.contains(f);
                return FilterChip(
                  label: Text(f),
                  selected: isSelected,
                  selectedColor: const Color(0xFFB2DFE6),
                  checkmarkColor: const Color(0xFF007E8F),
                  onSelected: (val) {
                    setState(() { val ? _selectedFacilities.add(f) : _selectedFacilities.remove(f); });
                  },
                );
              }).toList(),
            ),

            _input("Description", _descController, "Enter details...", lines: 3),

            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF007E8F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text("Save Unit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController c, String hint, {TextInputType kb = TextInputType.text, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 5),
        TextField(controller: c, keyboardType: kb, maxLines: lines, decoration: InputDecoration(hintText: hint, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
      ]),
    );
  }
}
