import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/model/profile_repository.dart';

class _LevelStep {
  final String code;
  final int threshold;
  const _LevelStep(this.code, this.threshold);
}

const List<_LevelStep> _levelSteps = [
  _LevelStep('basic', 0),
  _LevelStep('verified', 100),
  _LevelStep('reliable', 500),
  _LevelStep('golden', 1000),
  _LevelStep('elite', 5000),
  _LevelStep('legendary', 10000),
];

const Map<String, String> _levelEmoji = {
  'basic': '🔰',
  'verified': '✅',
  'reliable': '🥉',
  'golden': '🥇',
  'elite': '💎',
  'legendary': '👑',
};

const Map<String, Color> _levelColor = {
  'basic': AppColors.textSecondary,
  'verified': AppColors.primary,
  'reliable': Color(0xFFCD7F32),
  'golden': Color(0xFFD4A017),
  'elite': AppColors.purple,
  'legendary': Color(0xFFB8860B),
};

String _levelLabel(AppLocalizations l10n, String code) => switch (code) {
      'basic' => l10n.levelBasic,
      'verified' => l10n.levelVerified,
      'reliable' => l10n.levelReliable,
      'golden' => l10n.levelGolden,
      'elite' => l10n.levelElite,
      'legendary' => l10n.levelLegendary,
      _ => code,
    };

/// Real membership level card driven by the seller/customer profile's
/// completed-order count, mirroring the backend's SellerLevelService /
/// CustomerLevelService thresholds and discount/cashback perks.
class MembershipLevelCard extends StatefulWidget {
  final bool isSeller;

  const MembershipLevelCard({super.key, required this.isSeller});

  @override
  State<MembershipLevelCard> createState() => _MembershipLevelCardState();
}

class _MembershipLevelCardState extends State<MembershipLevelCard> {
  late final Future<
      ({
        int completedOrders,
        String levelCode,
        double? discountPercent,
        double? cashbackPercent,
      })?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<
      ({
        int completedOrders,
        String levelCode,
        double? discountPercent,
        double? cashbackPercent,
      })?> _load() async {
    final result = await sl<ProfileRepository>().getProfile(
      widget.isSeller ? 'Seller' : 'Customer',
    );
    return result.fold((_) => null, (profile) {
      final code = widget.isSeller
          ? (profile.sellerLevel ?? 'basic')
          : (profile.customerLevel ?? 'basic');
      return (
        completedOrders: profile.completedOrdersCount,
        levelCode: code,
        discountPercent: profile.levelDiscountPercent,
        cashbackPercent: profile.levelCashbackPercent,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _shell(child: const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          ));
        }
        if (data == null) return const SizedBox.shrink();

        final stepIndex = _levelSteps.indexWhere(
          (s) => s.code == data.levelCode,
        );
        final currentIndex = stepIndex < 0 ? 0 : stepIndex;
        final currentStep = _levelSteps[currentIndex];
        final isMaxLevel = currentIndex == _levelSteps.length - 1;
        final nextStep = isMaxLevel ? null : _levelSteps[currentIndex + 1];
        final color = _levelColor[currentStep.code] ?? AppColors.primary;
        final progress = isMaxLevel
            ? 1.0
            : ((data.completedOrders - currentStep.threshold) /
                    (nextStep!.threshold - currentStep.threshold))
                .clamp(0.0, 1.0);

        return _shell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        _levelEmoji[currentStep.code] ?? '🔰',
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _levelLabel(l10n, currentStep.code),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        Text(
                          isMaxLevel
                              ? l10n.membershipLevelMaxReached
                              : l10n.membershipLevelOrdersToNext(
                                  nextStep!.threshold - data.completedOrders,
                                  _levelLabel(l10n, nextStep.code),
                                ),
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: AppColors.inputBg,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              if ((data.discountPercent ?? 0) > 0 ||
                  (data.cashbackPercent ?? 0) > 0) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if ((data.discountPercent ?? 0) > 0)
                      _PerkChip(
                        text: l10n.membershipDiscountPerk(
                          data.discountPercent!.toStringAsFixed(0),
                        ),
                        color: AppColors.primary,
                      ),
                    if ((data.cashbackPercent ?? 0) > 0)
                      _PerkChip(
                        text: l10n.membershipCashbackPerk(
                          data.cashbackPercent!.toStringAsFixed(0),
                        ),
                        color: AppColors.orange,
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _shell({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      );
}

class _PerkChip extends StatelessWidget {
  final String text;
  final Color color;
  const _PerkChip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
