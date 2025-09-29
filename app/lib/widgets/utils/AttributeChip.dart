import 'package:flutter/material.dart';
import 'package:ruff/colors.dart';

class AttributeChip extends StatelessWidget {
  final String label;
  final Color? color;

  const AttributeChip({super.key, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        // color: Colors.brown[100],
        color: color ?? RuffColors.furnado,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: RuffColors.muddyPaws,
          style: BorderStyle.solid,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.shade200,
            offset: const Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: RuffColors.muddyPaws,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
