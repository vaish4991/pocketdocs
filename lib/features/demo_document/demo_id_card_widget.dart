import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';

/// Fictional demonstration ID card widget for UI testing only.
///
/// Safety invariants:
/// - Prominently displays "DEMO — NOT A VALID ID"
/// - Permanent diagonal "DEMO" watermark
/// - No official UIDAI logo, national emblem, or scannable QR code
/// - Uses obviously fictional `DEMO-0000-XXXX` identifier
class DemoIdCardWidget extends StatelessWidget {
  const DemoIdCardWidget({
    super.key,
    required this.card,
  });

  final DemoIdCardModel card;

  @override
  Widget build(BuildContext context) {
    final photoBytes = card.photoBase64 != null && card.photoBase64!.isNotEmpty
        ? base64Decode(card.photoBase64!)
        : null;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E293B),
            Color(0xFF312E81),
            Color(0xFF1E1B4B),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFF59E0B),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E1B4B).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main card content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Prominent DEMO warning header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                color: const Color(0xFFDC2626),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      AppConstants.demoIdBanner,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 68,
                          height: 82,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: photoBytes != null
                              ? Image.memory(photoBytes, fit: BoxFit.cover)
                              : const Icon(
                                  Icons.person_outline_rounded,
                                  color: Colors.white70,
                                  size: 38,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'POCKETDOCS SAMPLE CARD',
                                style: TextStyle(
                                  color: Color(0xFFFCD34D),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                card.fullName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'DOB: ${card.dateOfBirth}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Gender: ${card.gender}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (card.address.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Fictional Address: ${card.address.trim()}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'FICTIONAL ID',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            card.demoNumber,
                            style: const TextStyle(
                              color: Color(0xFFFCD34D),
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppConstants.demoIdDisclaimer,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 10.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Permanent diagonal DEMO watermark
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Transform.rotate(
                  angle: -math.pi / 7,
                  child: Text(
                    'DEMO',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.13),
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 10,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
