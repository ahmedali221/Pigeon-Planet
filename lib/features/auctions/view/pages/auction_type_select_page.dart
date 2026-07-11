import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import 'auction_create_multi_page.dart';
import 'auction_create_pair_page.dart';
import 'auction_create_racing_page.dart';
import 'auction_create_single_page.dart';

class AuctionTypeSelectPage extends StatelessWidget {
  const AuctionTypeSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PPWAppBar(
        title: 'نوع المزاد',
        showCartAction: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Text(
            'اختر نوع المزاد',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'حدد نوع المزاد الذي تريد إنشاءه',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          _TypeCard(
            icon: Icons.looks_one_rounded,
            color: AppColors.primary,
            title: 'مزاد فردي',
            description: 'طائر واحد — السعر يبدأ من تسعيرتك ويرتفع بالمزايدات',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuctionCreateSinglePage()),
            ),
          ),
          const SizedBox(height: 12),
          _TypeCard(
            icon: Icons.format_list_numbered_rounded,
            color: AppColors.blue,
            title: 'مزاد متعدد',
            description: 'طيور متعددة في مزاد واحد — كل طائر له سعر ومزايدات مستقلة',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuctionCreateMultiPage()),
            ),
          ),
          const SizedBox(height: 12),
          _TypeCard(
            icon: Icons.people_alt_rounded,
            color: AppColors.orange,
            title: 'مزاد زوجي',
            description: 'طائران بسعر واحد مشترك — ذكران أو أنثيان أو مختلطان',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuctionCreatePairPage()),
            ),
          ),
          const SizedBox(height: 12),
          _TypeCard(
            icon: Icons.flag_rounded,
            color: AppColors.error,
            title: 'مزاد سباق (One Loft Race)',
            description:
                'عدة طيور سباق — مزايدة مستقلة لكل طائر، مع عرض نتائج وتصنيف السباقات السابقة',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuctionCreateRacingPage()),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_back_ios_rounded,
                size: 16,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
