import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/advertise_chat_sheet.dart';
import '../widgets/advertise_images.dart';
import '../widgets/advertise_sections.dart';

const _navy = AppColors.advertiseNavy;
const _green = AppColors.advertiseGreen;

class AdvertisePage extends StatelessWidget {
  const AdvertisePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F3),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Hero(l10n: l10n),
            _StatsBar(l10n: l10n),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.advertiseIntro,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _navy.withValues(alpha: 0.7),
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const WhyAdvertiseSection(),
                  const SizedBox(height: 32),
                  const PlacementsSection(),
                  const SizedBox(height: 8),
                  const BrandMessageSection(),
                  const SizedBox(height: 32),
                  const TargetAudienceSection(),
                  const SizedBox(height: 32),
                  const EmotionalSection(),
                  const SizedBox(height: 32),
                  FinalCtaSection(onChatTap: () => showAdvertiseChatSheet(context)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final AppLocalizations l10n;
  const _Hero({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 288,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(kAdvertiseHeroImage, fit: BoxFit.cover),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xB3222B33), Color(0x80222B33), Color(0xE6222B33)],
              ),
            ),
          ),
          PositionedDirectional(
            top: 20,
            end: 16,
            child: SafeArea(
              bottom: false,
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const IconTheme(
                    data: IconThemeData(color: Colors.white, size: 18),
                    child: BackButtonIcon(),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.advertiseHeroEyebrow,
                    style: const TextStyle(
                      color: _green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.advertiseHeroTitleLine1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const Text(
                    'Pigeon Planet',
                    style: TextStyle(
                      color: _green,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.advertiseHeroSubtitle,
                    style: const TextStyle(
                      color: Color(0xBFFFFFFF),
                      fontSize: 11,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  final AppLocalizations l10n;
  const _StatsBar({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final stats = [
      (n: l10n.advertiseStatUsers, l: l10n.advertiseStatUsersLabel),
      (n: l10n.advertiseStatPlacements, l: l10n.advertiseStatPlacementsLabel),
      (n: l10n.advertiseStatEngagement, l: l10n.advertiseStatEngagementLabel),
      (n: l10n.advertiseStatSupport, l: l10n.advertiseStatSupportLabel),
    ];

    return Container(
      color: _navy,
      child: Row(
        children: stats
            .map(
              (s) => Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: Color(0x1AFFFFFF))),
                  ),
                  child: Column(
                    children: [
                      Text(
                        s.n,
                        style: const TextStyle(color: _green, fontWeight: FontWeight.w900, fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.l,
                        style: const TextStyle(color: Color(0x80FFFFFF), fontSize: 8),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
