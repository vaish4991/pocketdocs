import 'package:flutter/material.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';

/// Privacy Settings & Local Security Guarantee screen.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        Icons.smartphone_rounded,
        '100% Local Device Storage',
        'Version 1 of PocketDocs stores all documents, metadata, and activity logs locally on your device. No cloud backend is used.',
      ),
      (
        Icons.enhanced_encryption_rounded,
        'AES-256-GCM File Encryption',
        'Every uploaded PDF, image, and demo card is encrypted with a unique random nonce before being written to your app sandbox.',
      ),
      (
        Icons.key_rounded,
        'Hardware-Backed Key Storage',
        'Encryption keys and salted PIN hashes are stored in Android Keystore / iOS Keychain via Flutter Secure Storage — never in plain text.',
      ),
      (
        Icons.cloud_off_rounded,
        'Zero External Transmission',
        'PocketDocs never transmits document contents to external servers, analytics endpoints, or third-party APIs.',
      ),
      (
        Icons.gpp_maybe_outlined,
        'No Government Verification',
        AppConstants.independenceDisclaimer,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Security')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final (icon, title, body) = items[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          body,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.72),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
