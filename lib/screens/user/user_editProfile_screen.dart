import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  String name = "";
  String email = "";
  String phone = "";
  String photoUrl = "";
  String avatarStyle = "personas"; // API value
  String selectedAvatarLabel = "Illustration"; // UI label
  String avatarSeed = "";
  bool loading = true;
  late BuildContext rootContext;

  String diceBearUrl({required String style, required String seed}) {
    final safeSeed = Uri.encodeComponent(seed);
    return "https://api.dicebear.com/7.x/$style/png?seed=$safeSeed";
  }

  final Map<String, String> avatarStyles = {
    "Illustration": "personas",
    "Cartoon": "avataaars",
    "Robot": "bottts",
    "Pixel": "identicon",
    "Initials": "initials",
  };

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final data = doc.data() ?? {};

    final loadedAvatarStyle = data["avatarStyle"] ?? "personas";
    final loadedAvatarSeed = data["avatarSeed"] ?? user.uid;
    final generatedPhotoUrl =
        data["photoUrl"] ??
            diceBearUrl(style: loadedAvatarStyle, seed: loadedAvatarSeed);

    // ✅ If avatar fields missing, write once to Firestore
    if ((data["photoUrl"] ?? "").toString().isEmpty) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        "avatarStyle": loadedAvatarStyle,
        "avatarSeed": loadedAvatarSeed,
        "photoUrl": generatedPhotoUrl,
      });
    }

    final loadedStyle = data["avatarStyle"] ?? "personas";

    final label = avatarStyles.entries
        .firstWhere(
          (e) => e.value == loadedStyle,
      orElse: () => const MapEntry("Illustration", "personas"),
    )
        .key;


    setState(() {
      name =
          "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".trim();
      email = data["email"] ?? user.email ?? "";
      phone = data["phoneNumber"] ?? "";

      avatarStyle = loadedAvatarStyle;
      avatarSeed = loadedAvatarSeed;
      photoUrl = generatedPhotoUrl;

      selectedAvatarLabel = label;
      avatarStyle = loadedStyle; // keep API value too

      loading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    rootContext = context;
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF007E8F),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF007E8F), // Teal background matching the screenshot
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Profile Image Section
          Center(
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 53,
                    backgroundImage: photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : NetworkImage(
                      diceBearUrl(style: avatarStyle, seed: avatarSeed),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                // "Edit Photo" Button
                SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: _openAvatarModal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: const Text(
                      "Change Avatar",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Bottom White Sheet with Form Fields
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 30, left: 24, right: 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildEditableField(
                      label: "Name",
                      value: name,
                      onEdit: () => _openEditModal(
                        title: "Edit Name",
                        initialValue: name,
                        onSave: (newValue) async {
                          final parts = newValue.trim().split(RegExp(r"\s+"));

                          await _updateUserField({
                            "firstName": parts.first,
                            "lastName": parts.length > 1 ? parts.sublist(1).join(" ") : "",
                          });

                          setState(() => name = newValue);
                        },
                      ),
                    ),

                    _buildDivider(),

                    _buildEditableField(
                      label: "Email",
                      value: email,
                      onEdit: isGoogleUser ? null : _openEmailModal,
                      isGoogleManaged: isGoogleUser,
                    ),

                    _buildDivider(),

                    _buildEditableField(
                      label: "Password",
                      value: "••••••••",
                      onEdit: isGoogleUser ? null : _openPasswordModal,
                      isGoogleManaged: isGoogleUser,
                    ),

                    _buildDivider(),

                    _buildEditableField(
                      label: "Number",
                      value: phone?.isNotEmpty == true ? phone! : "Not set",
                      onEdit: () => _openEditModal(
                        title: "Edit Phone Number",
                        initialValue: phone,
                        onSave: (newValue) async {
                          await _updateUserField({"phoneNumber": newValue});
                          setState(() => phone = newValue);
                        },
                      ),
                    ),

                    // Extra space at bottom
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Update data
  Future<void> _updateUserField(Map<String, dynamic> data) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update(data);
  }

  // Helper widget to build the rows (Name, Email, etc.)
  Widget _buildEditableField({
    required String label,
    required String value,
    VoidCallback? onEdit,
    bool isGoogleManaged = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                if (isGoogleManaged) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Google",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),

        if (onEdit != null)
          IconButton(
            icon: Icon(Icons.edit, color: Colors.grey.shade400, size: 20),
            onPressed: onEdit,
          ),
      ],
    );
  }

  // Avatar Modal
  void _openAvatarModal() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        String tempStyle = avatarStyle;
        String tempSeed = avatarSeed.isEmpty ? uid : avatarSeed;

        String tempUrl() => diceBearUrl(style: tempStyle, seed: tempSeed);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Customize Avatar",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  CircleAvatar(
                    radius: 42,
                    backgroundImage: NetworkImage(tempUrl()),
                  ),
                  const SizedBox(height: 16),

                  // Style dropdown
                  DropdownButtonFormField<String>(
                    value: selectedAvatarLabel,
                    decoration: const InputDecoration(
                      labelText: "Avatar Style",
                      border: OutlineInputBorder(),
                    ),
                    items: avatarStyles.keys
                        .map(
                          (label) => DropdownMenuItem(
                        value: label,
                        child: Text(label),
                      ),
                    )
                        .toList(),
                    onChanged: (label) {
                      if (label == null) return;

                      setModalState(() {
                        selectedAvatarLabel = label;
                        tempStyle = avatarStyles[label]!; // API value
                      });
                    },
                  ),


                  const SizedBox(height: 12),

                  // Shuffle button
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final newSeed =
                        DateTime.now().millisecondsSinceEpoch.toString();
                        setModalState(() => tempSeed = newSeed);
                      },
                      icon: const Icon(Icons.shuffle),
                      label: const Text("Shuffle"),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Save
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007E8F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final newPhotoUrl = diceBearUrl(style: tempStyle, seed: tempSeed);

                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            .update({
                          "avatarStyle": tempStyle,
                          "avatarSeed": tempSeed,
                          "photoUrl": newPhotoUrl,
                        });

                        setState(() {
                          avatarStyle = tempStyle;
                          avatarSeed = tempSeed;
                          photoUrl = newPhotoUrl;
                        });

                        if (mounted) Navigator.pop(sheetContext);
                        _showSnack("Avatar updated successfully");
                      },
                      child: const Text("Save",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  // Edit Modal: Name, Phone Number
  void _openEditModal({
    required String title,
    required String initialValue,
    required Future<void> Function(String) onSave,
  }) {
    final controller = TextEditingController(text: initialValue);



    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    final value = controller.text.trim();
                    if (value.isEmpty) return;

                    try {
                      await onSave(value);

                      Navigator.pop(sheetContext); // close modal
                      _showSnack("$title updated successfully");
                    } catch (e) {
                      _showSnack("$title update failed", success: false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007E8F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Save",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  //Password Modal Helper
  void _openPasswordModal() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        String? errorMessage;
        bool isSubmitting = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Change Password",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  _passwordField("Current Password", currentController),
                  const SizedBox(height: 12),

                  _passwordField("New Password", newController),
                  const SizedBox(height: 12),

                  _passwordField("Confirm New Password", confirmController),

                  // 🔴 Inline error message
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                        setModalState(() {
                          errorMessage = null;
                          isSubmitting = true;
                        });

                        final current = currentController.text.trim();
                        final newPass = newController.text.trim();
                        final confirm = confirmController.text.trim();

                        if (current.isEmpty ||
                            newPass.isEmpty ||
                            confirm.isEmpty) {
                          setModalState(() {
                            errorMessage = "All fields are required";
                            isSubmitting = false;
                          });
                          return;
                        }

                        if (newPass != confirm) {
                          setModalState(() {
                            errorMessage = "New passwords do not match";
                            isSubmitting = false;
                          });
                          return;
                        }

                        if (newPass.length < 6) {
                          setModalState(() {
                            errorMessage =
                            "Password must be at least 6 characters";
                            isSubmitting = false;
                          });
                          return;
                        }

                        try {
                          final user =
                          FirebaseAuth.instance.currentUser!;
                          final credential =
                          EmailAuthProvider.credential(
                            email: user.email!,
                            password: current,
                          );

                          await user
                              .reauthenticateWithCredential(credential);
                          await user.updatePassword(newPass);

                          Navigator.pop(context); // ✅ close modal on success
                        } on FirebaseAuthException catch (e) {
                          setModalState(() {
                            switch (e.code) {
                              case 'wrong-password':
                                errorMessage =
                                "Current password is incorrect";
                                break;
                              case 'invalid-credential':
                                errorMessage = "Invalid credentials";
                                break;
                              case 'requires-recent-login':
                                errorMessage =
                                "Please log in again and retry";
                                break;
                              default:
                                errorMessage =
                                    e.message ?? "Password update failed";
                            }
                            isSubmitting = false;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007E8F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        "Update Password",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  Widget _passwordField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  // SnackBar
  void _showSnack(String message, {bool success = true}) {
    ScaffoldMessenger.of(rootContext)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: success ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  //Open edit modal for email
  void _openEmailModal() {
    final emailController = TextEditingController(text: email);
    final passwordController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        String? errorMessage;
        bool isSubmitting = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Change Email",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "New Email",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Current Password",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  // 🔴 Inline error
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                        final newEmail =
                        emailController.text.trim();
                        final password =
                        passwordController.text.trim();

                        setModalState(() {
                          errorMessage = null;
                          isSubmitting = true;
                        });

                        if (newEmail.isEmpty || password.isEmpty) {
                          setModalState(() {
                            errorMessage = "All fields are required";
                            isSubmitting = false;
                          });
                          return;
                        }

                        try {
                          final user = FirebaseAuth.instance.currentUser!;
                          await user.reload();

                          final credential = EmailAuthProvider.credential(
                            email: user.email!, // current auth email
                            password: password,
                          );

                          await user.reauthenticateWithCredential(credential);

                          // ✅ This SENDS verification email (doesn't change auth email yet)
                          await user.verifyBeforeUpdateEmail(newEmail);

                          if (!mounted) return;

                          Navigator.pop(context);
                          _showSnack("Verification email sent. Please verify to complete the change.");
                        } on FirebaseAuthException catch (e) {
                          setModalState(() {
                            switch (e.code) {
                              case 'wrong-password':
                                errorMessage = "Current password is incorrect";
                                break;
                              case 'email-already-in-use':
                                errorMessage = "This email is already in use";
                                break;
                              case 'requires-recent-login':
                                errorMessage = "Please log in again and retry";
                                break;
                              default:
                                errorMessage = e.message ?? "Email update failed";
                            }
                            isSubmitting = false;
                          });
                        }

                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007E8F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        "Update Email",
                        style:
                        TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Google signed in user
  bool get isGoogleUser {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    return user.providerData.any(
          (p) => p.providerId == 'google.com',
    );
  }

  // Helper for consistent spacing
  Widget _buildDivider() {
    return const SizedBox(height: 30);
  }
}