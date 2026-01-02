import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminManageUsersScreen extends StatefulWidget {
  const AdminManageUsersScreen({super.key});

  @override
  State<AdminManageUsersScreen> createState() => _AdminManageUsersScreenState();
}

class _AdminManageUsersScreenState extends State<AdminManageUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- LOGIC: DELETE USER ---
  Future<void> _deleteUser(String uid) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Remove User?"),
        content: const Text("This will permanently delete the account from Bunggas Homestay."),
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
      await _firestore.collection('users').doc(uid).delete();
    }
  }

  // --- LOGIC: EDIT USER ---
  void _editUserDetails(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final fNameController = TextEditingController(text: data['firstName'] ?? '');
    final lNameController = TextEditingController(text: data['lastName'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Customer"),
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
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF007E8F)),
            onPressed: () async {
              await doc.reference.update({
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
        title: const Text(
          "Manage All Users",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Use a clean stream. Sorting in Dart memory prevents missing-field errors.
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Connection Error"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // 1. Get all documents from the collection
          List<DocumentSnapshot> allUsers = snapshot.data!.docs;

          // 2. MANUAL SORT: Descending (Latest first)
          allUsers.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>;
            final dataB = b.data() as Map<String, dynamic>;

            // Fallback to start of time if createdAt is missing
            Timestamp tA = dataA['createdAt'] ?? Timestamp.fromMillisecondsSinceEpoch(0);
            Timestamp tB = dataB['createdAt'] ?? Timestamp.fromMillisecondsSinceEpoch(0);

            return tB.compareTo(tA);
          });

          if (allUsers.isEmpty) {
            return const Center(child: Text("No users registered yet."));
          }

          return ListView.builder(
            // --- THE SCROLL FIX: Bottom padding of 120 pixels ---
            padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 120),
            itemCount: allUsers.length,
            itemBuilder: (context, index) {
              final doc = allUsers[index];
              final data = doc.data() as Map<String, dynamic>;

              // Data mapping with fallbacks
              String fName = data['firstName'] ?? data['first_name'] ?? 'New';
              String lName = data['lastName'] ?? data['last_name'] ?? 'User';
              String email = data['email'] ?? 'No Email';
              String role = (data['role'] ?? 'user').toString().toLowerCase();

              // Highlight Admin accounts differently
              bool isAdmin = role == 'admin';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: Colors.black.withOpacity(0.05)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: isAdmin ? Colors.red.withOpacity(0.1) : const Color(0xFF007E8F).withOpacity(0.1),
                    child: Icon(
                      isAdmin ? Icons.admin_panel_settings : Icons.person,
                      color: isAdmin ? Colors.red : const Color(0xFF007E8F),
                    ),
                  ),
                  title: Text(
                    "$fName $lName",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(email, style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 5),
                      Text(
                        role.toUpperCase(),
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isAdmin ? Colors.red : Colors.grey
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                        onPressed: () => _editUserDetails(doc),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        onPressed: () => _deleteUser(doc.id),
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
