import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

const Map<String, Color> transferTypeColors = {
  'direct': AppColors.primary,
  'market': AppColors.orange,
  'auction': AppColors.purple,
};

Color transferTypeColor(String transferType) =>
    transferTypeColors[transferType] ?? AppColors.primary;

class TransferTypeBadge extends StatelessWidget {
  final String label;
  final Color color;
  const TransferTypeBadge({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class TransferProfileChip extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color color;
  const TransferProfileChip({
    super.key,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
