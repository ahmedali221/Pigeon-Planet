import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/constants/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

const _loftManagerSvgAsset = 'assets/Loft M.svg';
const _pigeonScheduleSvgAsset = 'assets/PPS.svg';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isSeller;

  /// True when the active profile is still pending admin approval. While
  /// pending, every branch besides Home would 403 on the backend as soon
  /// as the user tries to act — so only the Home tab is shown, to keep the
  /// nav bar from routing into screens that just fail (defense in depth;
  /// the backend permission layer is the real enforcement).
  final bool isPending;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isSeller,
    this.isPending = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    final sellerItems = [
      _NavItem(icon: Icons.home_rounded, label: l.alryysya, branchIndex: 0),
      _NavItem(icon: Icons.gavel_rounded, label: l.myAuctions, branchIndex: 1),
      _NavItem(
        svgAsset: _loftManagerSvgAsset,
        label: l.brnamjAlloft,
        branchIndex: 5,
        isLoft: true,
      ),
      _NavItem(
        icon: Icons.emoji_events_rounded,
        label: l.alntayj,
        branchIndex: 4,
      ),
      _NavItem(
        svgAsset: _pigeonScheduleSvgAsset,
        label: l.brnamjAlwft,
        branchIndex: 6,
      ),
    ];

    final customerItems = [
      _NavItem(icon: Icons.home_rounded, label: l.alryysya, branchIndex: 0),
      _NavItem(icon: Icons.gavel_rounded, label: l.auction7, branchIndex: 1),
      _NavItem(icon: Icons.storefront_rounded, label: l.almtjr, branchIndex: 2),
      _NavItem(
        svgAsset: _loftManagerSvgAsset,
        label: l.brnamjAlloft,
        branchIndex: 5,
        isLoft: true,
      ),
      _NavItem(
        icon: Icons.meeting_room_rounded,
        label: l.sellersNavLabel,
        branchIndex: 3,
      ),
      _NavItem(
        icon: Icons.emoji_events_rounded,
        label: l.alntayj,
        branchIndex: 4,
      ),
      _NavItem(
        svgAsset: _pigeonScheduleSvgAsset,
        label: l.brnamjAlwft,
        branchIndex: 6,
      ),
    ];

    final fullItems = isSeller ? sellerItems : customerItems;
    // Pending accounts only keep Home visible — every other tab leads to
    // an action that the backend will 403 on anyway.
    final items = isPending ? [fullItems.first] : fullItems;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: Row(
            children: items.map((item) {
              final active = item.branchIndex == currentIndex;
              if (item.isLoft) {
                return _LoftNavItem(
                  active: active,
                  icon: item.icon,
                  svgAsset: item.svgAsset,
                  label: item.label,
                  onTap: () => onTap(item.branchIndex),
                );
              }
              final color = active
                  ? AppColors.primary
                  : AppColors.textSecondary;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(item.branchIndex),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 3,
                        width: active ? 28 : 0,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(3),
                            bottomRight: Radius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      item.svgAsset != null
                          ? SvgPicture.asset(
                              item.svgAsset!,
                              width: 22,
                              height: 22,
                            )
                          : Icon(item.icon, size: 22, color: color),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.2,
                          fontWeight: active
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _LoftNavItem extends StatelessWidget {
  final bool active;
  final IconData? icon;
  final String? svgAsset;
  final String label;
  final VoidCallback onTap;

  const _LoftNavItem({
    required this.active,
    this.icon,
    this.svgAsset,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.translate(
              offset: const Offset(0, -14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: active ? 0.45 : 0.25,
                      ),
                      blurRadius: active ? 16 : 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: active
                          ? [AppColors.primary, AppColors.primaryDark]
                          : [AppColors.primaryLight, AppColors.primaryLight],
                    ),
                  ),
                  child: svgAsset != null
                      ? Padding(
                          padding: const EdgeInsets.all(9),
                          child: SvgPicture.asset(
                            svgAsset!,
                            fit: BoxFit.contain,
                          ),
                        )
                      : Icon(
                          icon,
                          color: active ? Colors.white : AppColors.primary,
                          size: 24,
                        ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -8),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  color: active ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData? icon;
  final String? svgAsset;
  final String label;
  final int branchIndex;
  final bool isLoft;

  _NavItem({
    this.icon,
    this.svgAsset,
    required this.label,
    required this.branchIndex,
    this.isLoft = false,
  });
}
