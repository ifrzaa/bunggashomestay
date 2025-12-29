import 'package:flutter/material.dart';

//Utils import
import '/utils/language_helper.dart';
// Service import
import '/services/user_service.dart';
//Widget import
import '/widgets/profile_field_row.dart';
import '/widgets/profile_modals.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final UserService _userService = UserService();

  // State variables
  String name = "";
  String email = "";
  String phone = "";
  String photoUrl = "";
  String avatarStyle = "personas";
  String avatarSeed = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await _userService.fetchUserProfile();
      if (!mounted) return;
      setState(() {
        name = "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".trim();
        email = data["email"];
        phone = data["phoneNumber"] ?? "";
        photoUrl = data["photoUrl"];
        avatarStyle = data["avatarStyle"];
        avatarSeed = data["avatarSeed"];
        loading = false;
      });
    } catch (e) {
      // Handle error (e.g., user not logged in)
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF007E8F),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF007E8F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          languageLogic.translate('edit_profile_title'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // --- Avatar Section ---
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 53,
                    backgroundImage: NetworkImage(photoUrl),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () => ProfileModals.showAvatarModal(
                      context,
                      currentStyle: avatarStyle,
                      currentSeed: avatarSeed,
                      // FIX: Parameter name match 'onSaveUIUpdate'
                      onSaveUIUpdate: (style, seed, url) {
                        setState(() {
                          avatarStyle = style;
                          avatarSeed = seed;
                          photoUrl = url;
                        });
                      },
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(languageLogic.translate('change_avatar')),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 30),

          // --- Form Section ---
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 30, left: 24, right: 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileFieldRow(
                      label: languageLogic.translate('name'),
                      value: name,
                      // FIX: Method name match 'showEditSimpleField'
                      onEdit: () => ProfileModals.showEditSimpleField(
                        context,
                        title: languageLogic.translate('edit_name'),
                        initialValue: name,
                        onSave: (newValue) async {
                          final parts = newValue.trim().split(RegExp(r"\s+"));
                          await _userService.updateUserFields({
                            "firstName": parts.first,
                            "lastName": parts.length > 1 ? parts.sublist(1).join(" ") : "",
                          });
                          setState(() => name = newValue);
                          _showSnack(languageLogic.translate('update_success'));
                        },
                      ),
                    ),
                    const SizedBox(height: 30),

                    ProfileFieldRow(
                      label: languageLogic.translate('email'),
                      value: email,
                      onEdit: _userService.isGoogleUser
                          ? null
                          : () => ProfileModals.showEmailModal(context, email),
                      isGoogleManaged: _userService.isGoogleUser,
                    ),

                    const SizedBox(height: 30),

                    ProfileFieldRow(
                      label: languageLogic.translate('password'),
                      value: "••••••••",
                      onEdit: _userService.isGoogleUser
                          ? null
                          : () => ProfileModals.showPasswordModal(context),
                      isGoogleManaged: _userService.isGoogleUser,
                    ),

                    const SizedBox(height: 30),

                    ProfileFieldRow(
                      label: languageLogic.translate('phone_number'),
                      value: phone.isNotEmpty ? phone : languageLogic.translate('not_set'),
                      // FIX: Method name match 'showEditSimpleField'
                      onEdit: () => ProfileModals.showEditSimpleField(
                        context,
                        title: languageLogic.translate('edit_phone'),
                        initialValue: phone,
                        onSave: (newValue) async {
                          await _userService.updateUserFields({"phoneNumber": newValue});
                          setState(() => phone = newValue);
                          _showSnack(languageLogic.translate('update_success'));
                        },
                      ),
                    ),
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

  void _showSnack(String message, {bool success = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}