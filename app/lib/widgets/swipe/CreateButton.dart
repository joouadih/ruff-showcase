import 'package:flutter/material.dart';

class CreateButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double opacity;
  final double size; // default button size
  final double iconSize; // default icon size
  final double bottomFraction; // fraction of screen height from bottom

  const CreateButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.color,
    this.opacity = 1.0,
    this.size = 54.0,
    this.iconSize = 32.0,
    this.bottomFraction = 0.05, // default 8% from bottom
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: MediaQuery.of(context).size.height * bottomFraction,
      left: 0,
      right: 0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withOpacity(opacity),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: iconSize, color: color),
        ),
      ),
    );
  }
}
