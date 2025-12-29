import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Utils import
import '/utils/language_helper.dart';

// Screen import
import 'user_favourite_screen.dart';
import 'user_editProfile_screen.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  String firstName = "";
  String lastName = "";
  String photoUrl = "";
  bool isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        isLoadingUser = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        setState(() {
          firstName = doc['firstName'] ?? "";
          lastName = doc['lastName'] ?? "";
          photoUrl = doc['photoUrl'] ?? "";
          isLoadingUser = false;
        });
      } else {
        setState(() {
          isLoadingUser = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
      setState(() {
        isLoadingUser = false;
      });
    }
  }

  // Delete Account logic (Auth + Firestore)
  Future<void> _deleteAccount() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final uid = user.uid;

      // Delete Firestore user document
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();

      // Delete Firebase Auth user
      await user.delete();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showReauthRequiredModal();
      } else {
        _showErrorSnackBar(e.message ?? "Failed to delete account");
      }
    } catch (e) {
      _showErrorSnackBar("Something went wrong. Please try again.");
    }
  }

  // Error Helper
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Re-auth required Modal
  void _showReauthRequiredModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning, color: Colors.orange, size: 40),
            const SizedBox(height: 12),
            Text(
              languageLogic.translate('reauth_title'), // Integrated
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              languageLogic.translate('reauth_desc'), // Integrated
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              },
              child: Text(languageLogic.translate('ok')), // Integrated
            ),
          ],
        ),
      ),
    );
  }

  // Delete Account Modal
  void _showDeleteAccountModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_forever, color: Colors.red, size: 40),
            const SizedBox(height: 12),
            Text(
              languageLogic.translate('delete_account'), // Integrated
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              languageLogic.translate('delete_desc'), // Integrated
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(languageLogic.translate('cancel')), // Integrated
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _deleteAccount();
                    },
                    child: Text(
                      languageLogic.translate('delete_confirm'), // Integrated
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // LANGUAGE SELECTION MODAL
  void _showLanguageModal() {
    final List<Map<String, dynamic>> languages = [
      {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
      {'code': 'ms', 'name': 'Bahasa Melayu', 'flag': '🇲🇾'},
      {'code': 'zh', 'name': 'Chinese', 'flag': '🇨🇳'},
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                languageLogic.translate('select_language'), // Integrated
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...languages.map((lang) {
                return ListTile(
                  leading: Text(lang['flag'], style: const TextStyle(fontSize: 24)),
                  title: Text(lang['name']),
                  trailing: (languageLogic.currentLocale.languageCode == lang['code'])
                      ? const Icon(Icons.check_circle, color: Color(0xFF007E8F))
                      : null,
                  onTap: () {
                    languageLogic.changeLanguage(Locale(lang['code']));
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  // Logout Modal
  void _showLogoutModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                languageLogic.translate('logout'), // Integrated
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                languageLogic.translate('logout_desc'), // Integrated
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  child: Text(
                    languageLogic.translate('logout'), // Integrated
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(languageLogic.translate('cancel')), // Integrated
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrapped in AnimatedBuilder to listen for language changes
    return AnimatedBuilder(
      animation: languageLogic,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF007E8F),
          appBar: AppBar(
            title: Text(
              languageLogic.translate('profile_title'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: Column(
            children: [
              const SizedBox(height: 40),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 120.0, left: 16, right: 16),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  languageLogic.translate('general_section'),
                                  style: const TextStyle(color: Colors.grey)),
                              _buildListTile(
                                Icons.language,
                                languageLogic.translate('language'),
                                onTap: _showLanguageModal,
                              ),
                              _buildListTile(
                                Icons.favorite_border,
                                languageLogic.translate('favorite'),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => FavoritesScreen()),
                                  );
                                },
                              ),
                              const SizedBox(height: 20),
                              Text(
                                  languageLogic.translate('preferences'),
                                  style: const TextStyle(color: Colors.grey)),
                              _buildListTile(
                                  Icons.shield_outlined,
                                  languageLogic.translate('legal')),
                              _buildListTile(Icons.help_outline,
                                  languageLogic.translate('help')),
                              _buildListTile(
                                Icons.delete_forever,
                                languageLogic.translate('delete_account'),
                                isDestructive: true,
                                onTap: _showDeleteAccountModal,
                              ),
                              _buildListTile(
                                  Icons.logout,
                                  languageLogic.translate('logout'),
                                  isDestructive: true,
                                  onTap: _showLogoutModal),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: -40,
                        left: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5))
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundImage: (photoUrl.isNotEmpty)
                                        ? NetworkImage(photoUrl)
                                        : null,
                                    child: (photoUrl.isEmpty)
                                        ? const Icon(Icons.person)
                                        : null,
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            isLoadingUser
                                                ? "loading"
                                                : "$firstName $lastName",
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16)),
                                        Text(
                                            FirebaseAuth.instance.currentUser
                                                ?.email ??
                                                "",
                                            style: const TextStyle(
                                                color: Colors.grey, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                              const EditProfileScreen()),
                                        );
                                      },
                                      icon: const Icon(Icons.edit_outlined))
                                ],
                              ),
                              const Divider(height: 30),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.verified,
                                          color: Colors.amber[700], size: 20),
                                      const SizedBox(width: 5),
                                      const Text("Tier Gold",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                  const Text("500 Points",
                                      style: TextStyle(
                                          color: Color(0xFF007E8F),
                                          fontWeight: FontWeight.bold)),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListTile(
      IconData icon,
      String title, {
        bool isDestructive = false,
        VoidCallback? onTap,
      }) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.black),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap,
    );
  }
}