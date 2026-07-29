import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_reference_data.dart';

/// Grid of pigeon-colour swatches. Tapping a swatch fills the colour (exactly
/// like the reference site). Uses `assets/colors/<value>.png` when present,
/// else draws the option's representative colour chip.
class PigeonColourPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const PigeonColourPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = PedigreeRef.pigeonColour(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selected != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Row(
              children: [
                _ColourDot(colour: selected.colour, size: 20),
                const SizedBox(width: 8),
                Text(
                  selected.en,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: PedigreeRef.pigeonColours.length,
          itemBuilder: (context, i) {
            final option = PedigreeRef.pigeonColours[i];
            return _ColourSwatch(
              option: option,
              selected: option.value == value,
              onTap: () => onChanged(option.value),
            );
          },
        ),
      ],
    );
  }
}

class _ColourSwatch extends StatelessWidget {
  final PigeonColourOption option;
  final bool selected;
  final VoidCallback onTap;

  const _ColourSwatch({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: option.en,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 2.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Swatch image when available, colour chip otherwise.
              Image.asset(
                option.asset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: option.colour),
              ),
              if (selected)
                const Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.check_circle,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColourDot extends StatelessWidget {
  final Color colour;
  final double size;

  const _ColourDot({required this.colour, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colour,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
    );
  }
}
