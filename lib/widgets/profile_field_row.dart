import 'package:flutter/material.dart';
import '/utils/language_helper.dart'; // Import your language helper

class ProfileFieldRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onEdit;
  final bool isGoogleManaged;

  const ProfileFieldRow({
    super.key,
    required this.label,
    required this.value,
    this.onEdit,
    this.isGoogleManaged = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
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
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      languageLogic.translate('google_account'),
                      style: const TextStyle(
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
}