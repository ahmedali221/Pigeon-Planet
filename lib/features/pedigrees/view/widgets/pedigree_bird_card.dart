import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_reference_data.dart';

class PedigreeBirdCard extends StatelessWidget {
  final PedigreeBirdModel bird;
  final VoidCallback onTap;

  const PedigreeBirdCard({super.key, required this.bird, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colour = PedigreeRef.pigeonColour(bird.colour);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colour?.colour ?? AppColors.inputBg,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: bird.photo.isNotEmpty
              ? Image.network(
                  bird.photo,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    bird.sex == 'male'
                        ? Icons.male
                        : bird.sex == 'female'
                        ? Icons.female
                        : Icons.help_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                )
              : Icon(
                  bird.sex == 'male'
                      ? Icons.male
                      : bird.sex == 'female'
                      ? Icons.female
                      : Icons.help_outline,
                  color: Colors.white,
                  size: 20,
                ),
        ),
        title: Text(
          bird.ringNumber,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.start,
        ),
        subtitle: bird.name.isEmpty
            ? null
            : Text(
                bird.name,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.start,
              ),
        trailing: const Icon(Icons.chevron_left, color: AppColors.textHint),
      ),
    );
  }
}
