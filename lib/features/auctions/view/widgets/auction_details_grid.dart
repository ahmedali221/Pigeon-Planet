import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

class AuctionDetailsGrid extends StatelessWidget {
  final Map<String, dynamic> data;
  final Widget? sellerTrailing;
  const AuctionDetailsGrid({super.key, required this.data, this.sellerTrailing});

  String _genderLabel(AppLocalizations l, String v) => switch (v) {
        'male'        => l.male,
        'female'      => l.female,
        'unspecified' => l.genderUnspecified,
        _             => '—',
      };

  IconData _genderIcon(String v) => switch (v) {
        'male'   => Icons.male_rounded,
        'female' => Icons.female_rounded,
        _        => Icons.help_outline_rounded,
      };

  Color _genderColor(String v) => switch (v) {
        'male'   => AppColors.blue,
        'female' => AppColors.red,
        _        => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final gender = data['gender'] as String? ?? '';
    final approximatePrice = data['approximatePrice'] as String?;
    final ageLabel = data['ageLabel'] as String?;
    final fatherLabel = data['fatherLabel'] as String?;
    final motherLabel = data['motherLabel'] as String?;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          AuctionDetailCell(
            label: l.ringNumber,
            value: data['ringNumber'] as String? ?? '—',
            icon: Icons.tag_rounded,
            iconColor: AppColors.primary,
            fullWidth: true,
          ),
          const SizedBox(height: 10),
          AuctionDetailCell(
            label: l.gender,
            value: _genderLabel(l, gender),
            icon: _genderIcon(gender),
            iconColor: _genderColor(gender),
            fullWidth: true,
          ),
          if (approximatePrice != null && approximatePrice.isNotEmpty) ...[
            const SizedBox(height: 10),
            AuctionDetailCell(
              label: l.pedigreeApproximatePriceLabel,
              value: approximatePrice,
              icon: Icons.price_check_rounded,
              iconColor: AppColors.primary,
              fullWidth: true,
            ),
          ],
          // Squab Pair info (spec type 4) — age + parent data, shown only
          // when the seller recorded it.
          if (ageLabel != null) ...[
            const SizedBox(height: 10),
            AuctionDetailCell(
              label: l.pedigreeBirthdayLabel,
              value: ageLabel,
              icon: Icons.cake_outlined,
              iconColor: AppColors.primary,
              fullWidth: true,
            ),
          ],
          if (fatherLabel != null) ...[
            const SizedBox(height: 10),
            AuctionDetailCell(
              label: l.pedigreeFatherLabel,
              value: fatherLabel,
              icon: Icons.male_rounded,
              iconColor: AppColors.blue,
              fullWidth: true,
            ),
          ],
          if (motherLabel != null) ...[
            const SizedBox(height: 10),
            AuctionDetailCell(
              label: l.pedigreeMotherLabel,
              value: motherLabel,
              icon: Icons.female_rounded,
              iconColor: AppColors.red,
              fullWidth: true,
            ),
          ],
          const SizedBox(height: 10),
          // breeder row (full width)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.blue,
                  child: Text(
                    (data['breeder'] as String? ?? '?').isNotEmpty
                        ? (data['breeder'] as String)[0]
                        : '?',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.breeder,
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        data['breeder'] as String? ?? '—',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (sellerTrailing != null) ...[
                  const SizedBox(width: 8),
                  sellerTrailing!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuctionDetailCell extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final bool fullWidth;

  const AuctionDetailCell({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text(value,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
