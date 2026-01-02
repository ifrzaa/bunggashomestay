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

  // --- LOGIC: RESTORE MISSING CUSTOMERS WITH BOOKINGS ---
  // This function ensures that users with historical bookings are visible
  Future<void> _handleRestore() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Syncing the specific UIDs from your Firebase Authentication screenshot
      await _authService.runBulkSyncFromScreenshot();

      if (mounted) Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Restore Successful! Active bookings are now linked to names.")),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Restore Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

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
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text("Manage All Users",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Use this to fix users who booked but aren't showing in the list
          IconButton(
            icon: Icon(Icons.settings_backup_restore, color: primaryTeal),
            onPressed: _handleRestore,
            tooltip: "Restore Missing Bookers",
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Streaming from the 'users' collection
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text("No users in Firestore."),
                  const Text("Click Restore to link historical bookings.", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 10),
                  ElevatedButton(onPressed: _handleRestore, child: const Text("Sync Now")),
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

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F2F7), // Brand UI design
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Color(0xFF007E8F))),
                  title: Text("${data['firstName']} ${data['lastName']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${data['email']}\nROLE: $role"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showUpdateDialog(docs[index])),
                      IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _authService.deleteUserFirestore(docs[index].id)),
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
