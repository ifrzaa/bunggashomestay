import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class AdminManageUsersScreen extends StatefulWidget {
  const AdminManageUsersScreen({super.key});

  @override
  State<AdminManageUsersScreen> createState() => _AdminManageUsersScreenState();
}

class _AdminManageUsersScreenState extends State<AdminManageUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // --- FUNCTION: DELETE USER ---
  // Permanently removes the user details from the Firestore 'users' collection
  Future<void> _deleteUser(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete User?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure? This user data will be permanently removed from Bunggas Homestay."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      // Calls the Firestore delete logic
      await _firestore.collection('users').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User successfully removed from records")),
      );
    }
  }

  // --- FUNCTION: UPDATE DIALOG ---
  // Recreates the "Update Customer" layout from your dashboard screenshots
  void _showUpdateDialog(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final fNameCtrl = TextEditingController(text: data['firstName'] ?? '');
    final lNameCtrl = TextEditingController(text: data['lastName'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        title: const Center(child: Text("Update Customer", style: TextStyle(fontWeight: FontWeight.bold))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: fNameCtrl, decoration: const InputDecoration(labelText: "First Name")),
            TextField(controller: lNameCtrl, decoration: const InputDecoration(labelText: "Last Name")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007E8F), // Teal brand color
                shape: const StadiumBorder()
            ),
            onPressed: () async {
              // Updates the existing record in Firestore
              await doc.reference.update({
                'firstName': fNameCtrl.text,
                'lastName': lNameCtrl.text,
              });
              Navigator.pop(context);
            },
            child: const Text("Update", style: TextStyle(color: Colors.white)),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Manage All Users",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // REAL-TIME: Listening to 'users' collection to show Customers, Hosts, and Admins
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // Diagnostic message if the list is still empty
          if (docs.isEmpty) {
            return const Center(
              child: Text("No users found in Firestore records. Check collection naming."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String docId = docs[index].id;

              // Extracting data including the Role
              String fName = data['firstName'] ?? 'New';
              String lName = data['lastName'] ?? 'User';
              String email = data['email'] ?? 'No Email';
              String role = (data['role'] ?? 'user').toString().toUpperCase();

              bool isAdmin = role == 'ADMIN';
              bool isHost = role == 'HOST';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F2F7), // Lavender-Grey background from screenshot
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      isAdmin ? Icons.admin_panel_settings : (isHost ? Icons.home_work : Icons.person),
                      color: isAdmin ? Colors.red : const Color(0xFF007E8F),
                    ),
                  ),
                  title: Text("$fName $lName", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(email, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 5),
                      Text(role, style: TextStyle(
                          color: isAdmin ? Colors.red : (isHost ? Colors.orange : Colors.grey),
                          fontWeight: FontWeight.bold, fontSize: 11)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Blue pencil icon for Editing
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showUpdateDialog(docs[index]),
                      ),
                      // Red trash icon for Deleting
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _deleteUser(docId),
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
