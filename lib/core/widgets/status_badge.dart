import 'package:flutter/material.dart';

/// Compact pill badge indicating document origin or verification status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  factory StatusBadge.userUploaded() {
    return const StatusBadge(
      label: 'User Uploaded',
      backgroundColor: Color(0xFFE0F2FE),
      foregroundColor: Color(0xFF0369A1),
      icon: Icons.upload_file_rounded,
    );
  }

  factory StatusBadge.unverified() {
    return const StatusBadge(
      label: 'Unverified',
      backgroundColor: Color(0xFFFEF3C7),
      foregroundColor: Color(0xFFB45309),
      icon: Icons.info_outline_rounded,
    );
  }

  factory StatusBadge.demoDocument() {
    return const StatusBadge(
      label: 'Demo Document',
      backgroundColor: Color(0xFFFEE2E2),
      foregroundColor: Color(0xFFB91C1C),
      icon: Icons.science_outlined,
    );
  }

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
