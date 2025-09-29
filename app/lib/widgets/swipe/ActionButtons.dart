import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';

class ActionButtons extends StatelessWidget {
  const ActionButtons({
    super.key,
    required this.onCancel,
    required this.onLike,
    this.bottomFraction = 0.05, // default
  });

  // Callbacks
  final VoidCallback onCancel;
  final VoidCallback onLike;
  final double bottomFraction;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom:
          MediaQuery.of(context).size.height *
          bottomFraction, // distance from bottom
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Cancel button
          _buildCircleButton(
            icon: Icons.close,
            onTap: onCancel,
            color: RuffColors.muddyPaws,
            opacity: 0.1,
          ),

          // Like button
          _buildCircleButton(
            icon: Icons.favorite,
            onTap: onLike,
            color: RuffColors.puppyBelly,
            opacity: 0.3,
          ),
        ],
      ),
    );
  }

  // Helper widget
  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
    required double opacity,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: color.withOpacity(opacity),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 32, color: color),
      ),
    );
  }
}
