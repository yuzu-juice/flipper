import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PdfViewerMenu extends StatelessWidget {
  final VoidCallback onToggleOrientation;

  const PdfViewerMenu({super.key, required this.onToggleOrientation});

  static void show(BuildContext context, VoidCallback onToggleOrientation) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      elevation: 0,
      isScrollControlled: true,
      builder: (context) {
        return PdfViewerMenu(onToggleOrientation: onToggleOrientation);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use SafeArea to ensure the menu respects device bottom notch/home indicator
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        decoration: BoxDecoration(
          // Modern dark theme background with high transparency for blur effect
          color: const Color(0xFF1C1C1E).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(44),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 40,
              spreadRadius: -5,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(44),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _MenuButton(
                    icon: Icons.home_filled,
                    label: 'ホーム',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context); // Close menu
                      Navigator.pop(context); // Exit viewer
                    },
                  ),
                  Container(
                    width: 1,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                  _MenuButton(
                    icon: Icons.screen_rotation_rounded,
                    label: '回転',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                      onToggleOrientation();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: Colors.white.withValues(alpha: 0.1),
        highlightColor: Colors.white.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Colors.white.withValues(alpha: 0.95),
                size: 26,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
