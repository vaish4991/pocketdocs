import 'package:flutter/material.dart';
import 'package:pocketdocs/core/theme/app_theme.dart';

/// Original PocketDocs brand mark (wallet + document shield).
class PocketDocsLogo extends StatelessWidget {
  const PocketDocsLogo({
    super.key,
    this.size = 40,
    this.onDark = false,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? [Colors.white.withValues(alpha: 0.24), Colors.white.withValues(alpha: 0.10)]
              : [AppTheme.royalBlue, AppTheme.royalBlueDark],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: onDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5)
            : null,
        boxShadow: onDark
            ? null
            : [
                BoxShadow(
                  color: AppTheme.royalBlue.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: size * 0.54,
          ),
          Positioned(
            right: size * 0.16,
            bottom: size * 0.16,
            child: Container(
              padding: EdgeInsets.all(size * 0.04),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8),
                shape: BoxShape.circle,
                border: Border.all(
                  color: onDark ? AppTheme.royalBlueDark : Colors.white,
                  width: 1.2,
                ),
              ),
              child: Icon(
                Icons.description_rounded,
                color: Colors.white,
                size: size * 0.22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
