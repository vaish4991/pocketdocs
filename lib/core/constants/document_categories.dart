import 'package:flutter/material.dart';

/// Document categories supported in PocketDocs.
enum DocumentCategory {
  identity(
    id: 'identity',
    label: 'Identity Documents',
    shortLabel: 'Identity',
    icon: Icons.badge_outlined,
    color: Color(0xFF1D4ED8),
  ),
  education(
    id: 'education',
    label: 'Education Documents',
    shortLabel: 'Education',
    icon: Icons.school_outlined,
    color: Color(0xFF7C3AED),
  ),
  financial(
    id: 'financial',
    label: 'Financial Documents',
    shortLabel: 'Financial',
    icon: Icons.account_balance_wallet_outlined,
    color: Color(0xFF0D9488),
  ),
  vehicle(
    id: 'vehicle',
    label: 'Vehicle Documents',
    shortLabel: 'Vehicle',
    icon: Icons.directions_car_outlined,
    color: Color(0xFFD97706),
  ),
  personal(
    id: 'personal',
    label: 'Personal Documents',
    shortLabel: 'Personal',
    icon: Icons.folder_shared_outlined,
    color: Color(0xFF0284C7),
  ),
  other(
    id: 'other',
    label: 'Other Documents',
    shortLabel: 'Other',
    icon: Icons.description_outlined,
    color: Color(0xFF475569),
  );

  const DocumentCategory({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final String shortLabel;
  final IconData icon;
  final Color color;

  static DocumentCategory fromId(String id) {
    return DocumentCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => DocumentCategory.other,
    );
  }
}

/// Origin / verification status of a stored document.
///
/// PocketDocs NEVER represents uploaded documents as government-issued or verified.
enum DocumentOriginType {
  userUploaded(
    id: 'user_uploaded',
    badgeLabel: 'User Uploaded',
    statusLabel: 'Unverified',
  ),
  demoDocument(
    id: 'demo_document',
    badgeLabel: 'Demo Document',
    statusLabel: 'Demo Only',
  );

  const DocumentOriginType({
    required this.id,
    required this.badgeLabel,
    required this.statusLabel,
  });

  final String id;
  final String badgeLabel;
  final String statusLabel;

  static DocumentOriginType fromId(String id) {
    return DocumentOriginType.values.firstWhere(
      (t) => t.id == id,
      orElse: () => DocumentOriginType.userUploaded,
    );
  }
}

/// File types supported by PocketDocs.
enum DocumentFileType {
  pdf(id: 'pdf', label: 'PDF'),
  image(id: 'image', label: 'IMAGE'),
  demoCard(id: 'demo_card', label: 'DEMO CARD');

  const DocumentFileType({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;

  static DocumentFileType fromId(String id) {
    return DocumentFileType.values.firstWhere(
      (t) => t.id == id,
      orElse: () => DocumentFileType.pdf,
    );
  }
}
