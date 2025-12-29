import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '/utils/language_helper.dart';
import '/services/user_service.dart';

class ProfileModals {
  // We instantiate the service to use its methods
  static final UserService _userService = UserService();

  // Color constant to match your theme
  static const Color _themeColor = Color(0xFF007E8F);

  // ===========================================================================
  // 1. GENERIC TEXT EDIT MODAL (Name, Phone)
  // ===========================================================================
  static void showEditSimpleField(
      BuildContext context, {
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
                decoration: const InputDecoration(border: OutlineInputBorder()),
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
                      if (context.mounted) Navigator.pop(sheetContext);
                    } catch (e) {
                      _showSnack(context, "$title update failed", success: false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _themeColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    languageLogic.translate('save'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // 2. AVATAR SELECTION MODAL
  // ===========================================================================
  static void showAvatarModal(
      BuildContext context, {
        required String currentStyle,
        required String currentSeed,
        required Function(String style, String seed, String url) onSaveUIUpdate,
      }) {
    final Map<String, String> avatarStyles = {
      "Illustration": "personas",
      "Cartoon": "avataaars",
      "Robot": "bottts",
      "Pixel": "identicon",
      "Initials": "initials",
    };

    // Find the label for the current style (e.g., "personas" -> "Illustration")
    String selectedLabel = avatarStyles.entries
        .firstWhere(
          (e) => e.value == currentStyle,
      orElse: () => const MapEntry("Illustration", "personas"),
    )
        .key;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        // Local state for the modal preview
        String tempStyle = currentStyle;
        String tempSeed = currentSeed;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final previewUrl = _userService.getDiceBearUrl(
                style: tempStyle, seed: tempSeed);

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(languageLogic.translate('customize_avatar'),
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  // Avatar Preview
                  CircleAvatar(
                    radius: 42,
                    backgroundImage: NetworkImage(previewUrl),
                  ),
                  const SizedBox(height: 16),

                  // Dropdown
                  DropdownButtonFormField<String>(
                    value: selectedLabel,
                    decoration: InputDecoration(
                      labelText: languageLogic.translate('avatar_style'),
                      border: const OutlineInputBorder(),
                    ),
                    items: avatarStyles.keys.map((label) {
                      return DropdownMenuItem(value: label, child: Text(label));
                    }).toList(),
                    onChanged: (label) {
                      if (label == null) return;
                      setModalState(() {
                        selectedLabel = label;
                        tempStyle = avatarStyles[label]!;
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  // Shuffle Button
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setModalState(() {
                          tempSeed =
                              DateTime.now().millisecondsSinceEpoch.toString();
                        });
                      },
                      icon: const Icon(Icons.shuffle),
                      label: Text(languageLogic.translate('shuffle')),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _themeColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        // 1. Generate final URL
                        final newUrl = _userService.getDiceBearUrl(
                            style: tempStyle, seed: tempSeed);

                        // 2. Save to Firebase
                        await _userService.updateUserFields({
                          "avatarStyle": tempStyle,
                          "avatarSeed": tempSeed,
                          "photoUrl": newUrl,
                        });

                        // 3. Update Parent UI
                        onSaveUIUpdate(tempStyle, tempSeed, newUrl);

                        if (context.mounted) Navigator.pop(sheetContext);
                        _showSnack(context,
                            "Avatar ${languageLogic.translate('update_success')}");
                      },
                      child: Text(
                        languageLogic.translate('save'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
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

  // ===========================================================================
  // 3. PASSWORD CHANGE MODAL
  // ===========================================================================
  static void showPasswordModal(BuildContext context) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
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
                  Text(
                    languageLogic.translate('change_password'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _buildPasswordField(
                      languageLogic.translate('current_password'),
                      currentController),
                  const SizedBox(height: 12),
                  _buildPasswordField(
                      languageLogic.translate('new_password'), newController),
                  const SizedBox(height: 12),
                  _buildPasswordField(
                      languageLogic.translate('confirm_password'),
                      confirmController),
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(errorMessage!,
                          style: const TextStyle(color: Colors.red, fontSize: 13)),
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

                        // Simple Validation
                        if (current.isEmpty ||
                            newPass.isEmpty ||
                            confirm.isEmpty) {
                          setModalState(() {
                            errorMessage = languageLogic
                                .translate('field_required');
                            isSubmitting = false;
                          });
                          return;
                        }
                        if (newPass != confirm) {
                          setModalState(() {
                            errorMessage = languageLogic
                                .translate('password_mismatch');
                            isSubmitting = false;
                          });
                          return;
                        }
                        if (newPass.length < 6) {
                          setModalState(() {
                            errorMessage = languageLogic
                                .translate('password_min_len');
                            isSubmitting = false;
                          });
                          return;
                        }

                        // Call Service
                        try {
                          await _userService.updatePassword(
                              current, newPass);
                          if (context.mounted) Navigator.pop(sheetContext);
                          _showSnack(context, "Password updated successfully");
                        } on FirebaseAuthException catch (e) {
                          setModalState(() {
                            errorMessage = _mapAuthError(e.code);
                            isSubmitting = false;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _themeColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : Text(languageLogic.translate('save'),
                          style:
                          const TextStyle(fontWeight: FontWeight.bold)),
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

  // ===========================================================================
  // 4. EMAIL CHANGE MODAL
  // ===========================================================================
  static void showEmailModal(BuildContext context, String currentEmail) {
    final emailController = TextEditingController(text: currentEmail);
    final passwordController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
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
                  Text(
                    languageLogic.translate('change_email'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: languageLogic.translate('new_email'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: languageLogic.translate('current_password'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(errorMessage!,
                          style: const TextStyle(color: Colors.red, fontSize: 13)),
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

                        final newEmail = emailController.text.trim();
                        final password = passwordController.text.trim();

                        if (newEmail.isEmpty || password.isEmpty) {
                          setModalState(() {
                            errorMessage = "All fields are required";
                            isSubmitting = false;
                          });
                          return;
                        }

                        try {
                          await _userService.updateEmail(
                              newEmail, password);
                          if (context.mounted) Navigator.pop(sheetContext);
                          _showSnack(
                              context, languageLogic.translate('email_sent_msg'));
                        } on FirebaseAuthException catch (e) {
                          setModalState(() {
                            errorMessage = _mapAuthError(e.code);
                            isSubmitting = false;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _themeColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : Text(languageLogic.translate('save'),
                          style:
                          const TextStyle(fontWeight: FontWeight.bold)),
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

  // ===========================================================================
  // PRIVATE HELPERS
  // ===========================================================================

  static Widget _buildPasswordField(
      String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  static void _showSnack(BuildContext context, String message,
      {bool success = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static String _mapAuthError(String code) {
    switch (code) {
      case 'wrong-password':
        return "Current password is incorrect";
      case 'invalid-credential':
        return "Invalid credentials";
      case 'email-already-in-use':
        return "This email is already in use";
      case 'requires-recent-login':
        return "Please log in again and retry";
      case 'weak-password':
        return "Password is too weak";
      default:
        return "An error occurred. Please try again.";
    }
  }
}