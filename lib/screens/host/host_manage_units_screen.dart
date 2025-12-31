import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class HostManageUnitsScreen extends StatefulWidget {
  const HostManageUnitsScreen({super.key});

  @override
  State<HostManageUnitsScreen> createState() => _HostManageUnitsScreenState();
}

class _HostManageUnitsScreenState extends State<HostManageUnitsScreen> {
  final Color primaryTeal = const Color(0xFF007E8F);

  // Function to handle unit deletion
  Future<void> _deleteRoom(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Unit"),
        content: const Text("Are you sure you want to delete this room? This action cannot be undone."),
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
        await FirebaseFirestore.instance.collection('rooms').doc(docId).delete();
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
      builder: (context) => const AddRoomForm(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Room", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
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
              .collection('rooms')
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
                return _buildRoomCard(
                    doc.id, // Pass ID for deletion
                    d['name'] ?? "Homestay",
                    d['bedroomType'] ?? "Standard",
                    "RM${d['price']}",
                    d['facilities'] ?? "",
                    d['imageUrl'] ?? "",
                    d['rating']?.toString() ?? "4.8");
              },
            );
          }),
    );
  }

  Widget _buildRoomCard(String docId, String title, String floor, String price, String facilities, String imgUrl, String rating) {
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
                    : Container(height: 200, color: Colors.grey[200], child: const Icon(Icons.image, size: 50)),
              ),
              // Delete Button
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => _deleteRoom(docId),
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

// AddRoomForm class stays the same as your provided code
class AddRoomForm extends StatefulWidget {
  const AddRoomForm({super.key});

  @override
  State<AddRoomForm> createState() => _AddRoomFormState();
}

class _AddRoomFormState extends State<AddRoomForm> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bedroomCountController = TextEditingController();
  final TextEditingController _bedroomTypeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  File? _image;
  bool _isSaving = false;

  final List<String> _facilitiesList = ["Aircond", "Kitchen", "Wifi", "Karaoke Set"];
  final List<String> _selectedFacilities = [];

  Future<void> _pickImage() async {
    final res = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 80);
    if (res != null) setState(() => _image = File(res.path));
  }

  Future<void> _handleSave() async {
    if (_image == null || _nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all required fields and pick an image")));
      return;
    }

    setState(() => _isSaving = true);
    try {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference ref = FirebaseStorage.instance.ref().child('rooms/$fileName');
      UploadTask uploadTask = ref.putFile(_image!);
      TaskSnapshot snapshot = await uploadTask;
      String url = await snapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('rooms').add({
        'name': _nameController.text,
        'bedrooms': int.tryParse(_bedroomCountController.text) ?? 1,
        'bedroomType': _bedroomTypeController.text,
        'facilities': _selectedFacilities.join(", "),
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'description': _descController.text,
        'imageUrl': url,
        'status': 'Available',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Room saved successfully!"), backgroundColor: Colors.green));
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
            const Text("Add New Room", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 140, width: double.infinity,
                decoration: BoxDecoration(color: const Color(0xFFF2FBFC), border: Border.all(color: const Color(0xFF007E8F), style: BorderStyle.solid), borderRadius: BorderRadius.circular(12)),
                child: _image != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_image!, fit: BoxFit.cover))
                    : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.link, color: Color(0xFF007E8F)), Text("Upload Room Photo", style: TextStyle(color: Color(0xFF007E8F), fontWeight: FontWeight.bold))]),
              ),
            ),
            _input("Unit Name", _nameController, "Enter Name"),
            _input("Bedrooms (Number)", _bedroomCountController, "e.g. 2", kb: TextInputType.number),
            _input("Bedroom Type", _bedroomTypeController, "e.g. Standard"),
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
            _input("Price", _priceController, "Amount in RM", kb: TextInputType.number),
            _input("Description", _descController, "Details...", lines: 3),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF007E8F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text("Save", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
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
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        TextField(controller: c, keyboardType: kb, maxLines: lines, decoration: InputDecoration(hintText: hint, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
      ]),
    );
  }
}
