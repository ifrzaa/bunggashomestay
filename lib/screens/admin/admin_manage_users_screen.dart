import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class AdminManageUsersScreen extends StatefulWidget {
  const AdminManageUsersScreen({super.key});

  @override
  State<AdminManageUsersScreen> createState() => _AdminManageUsersScreenState();
}

class _AdminManageUsersScreenState extends State<AdminManageUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final Color primaryTeal = const Color(0xFF007E8F);

  // --- LOGIC: UPDATE DIALOG (EDIT) ---
  // Recreates the "Update Customer" layout to fix name errors
  void _showUpdateDialog(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final fNameController = TextEditingController(text: data['firstName'] ?? '');
    final lNameController = TextEditingController(text: data['lastName'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        title: const Center(child: Text("Update Customer", style: TextStyle(fontWeight: FontWeight.bold))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: fNameController, decoration: const InputDecoration(labelText: "First Name")),
            TextField(controller: lNameController, decoration: const InputDecoration(labelText: "Last Name")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryTeal, shape: const StadiumBorder()),
            onPressed: () async {
              // Updates the fields in Firestore to keep records accurate
              await _authService.updateUserDetails(doc.id, {
                'firstName': fNameController.text,
                'lastName': lNameController.text,
              });
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Update", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- LOGIC: DELETE CONFIRMATION ---
  void _confirmDelete(String uid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User?"),
        content: const Text("This removes their profile from the database. It does not delete them from Authentication."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await _authService.deleteUserFirestore(uid);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text("Manage All Users",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Streaming from the 'users' collection
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("No users found in Firestore."),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              String role = (data['role'] ?? 'user').toString().toUpperCase();
              String email = data['email'] ?? 'No Email';
              String firstName = data['firstName'] ?? 'Unknown';
              String lastName = data['lastName'] ?? '';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F2F7), // Brand UI design
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Color(0xFF007E8F))),
                  title: Text("$firstName $lastName", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("$email\nROLE: $role"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showUpdateDialog(docs[index])
                      ),
                      IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _confirmDelete(docs[index].id)
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}