import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import 'advertise_images.dart';
import 'advertise_placement_mockups.dart';

const _navy = AppColors.advertiseNavy;
const _green = AppColors.advertiseGreen;

class SectionEyebrow extends StatelessWidget {
  final String text;
  const SectionEyebrow(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _green,
        fontSize: 9,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }
}

class WhyAdvertiseSection extends StatelessWidget {
  const WhyAdvertiseSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = [
      (icon: '🎯', title: l10n.advertiseWhyCard1Title, desc: l10n.advertiseWhyCard1Desc),
      (icon: '👁️', title: l10n.advertiseWhyCard2Title, desc: l10n.advertiseWhyCard2Desc),
      (icon: '🚀', title: l10n.advertiseWhyCard3Title, desc: l10n.advertiseWhyCard3Desc),
      (icon: '🤝', title: l10n.advertiseWhyCard4Title, desc: l10n.advertiseWhyCard4Desc),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionEyebrow(l10n.advertiseWhyEyebrow),
        const SizedBox(height: 4),
        Text(
          l10n.advertiseWhyTitle,
          style: const TextStyle(color: _navy, fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.advertiseWhySubtitle,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.92,
          children: cards
              .map((c) => _WhyCard(icon: c.icon, title: c.title, desc: c.desc))
              .toList(),
        ),
      ],
    );
  }
}

class _WhyCard extends StatelessWidget {
  final String icon;
  final String title;
  final String desc;
  const _WhyCard({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(color: _navy, fontWeight: FontWeight.w900, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              desc,
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class PlacementsSection extends StatelessWidget {
  const PlacementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final placements = [
      (
        accent: _green,
        accentBg: const Color(0xFFECFDF3),
        label: l10n.advertisePlacementBannerLabel,
        sub: l10n.advertisePlacementBannerSub,
        desc: l10n.advertisePlacementBannerDesc,
        mockup: const MockupBanner(),
      ),
      (
        accent: const Color(0xFFF59E0B),
        accentBg: const Color(0xFFFFFBEB),
        label: l10n.advertisePlacementAuctionsLabel,
        sub: l10n.advertisePlacementAuctionsSub,
        desc: l10n.advertisePlacementAuctionsDesc,
        mockup: const MockupAuctions(),
      ),
      (
        accent: const Color(0xFF8B5CF6),
        accentBg: const Color(0xFFFAF5FF),
        label: l10n.advertisePlacementStoreLabel,
        sub: l10n.advertisePlacementStoreSub,
        desc: l10n.advertisePlacementStoreDesc,
        mockup: const MockupStore(),
      ),
      (
        accent: const Color(0xFF3B82F6),
        accentBg: const Color(0xFFEFF6FF),
        label: l10n.advertisePlacementHomeLabel,
        sub: l10n.advertisePlacementHomeSub,
        desc: l10n.advertisePlacementHomeDesc,
        mockup: const MockupHome(),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionEyebrow(l10n.advertisePlacementsEyebrow),
        const SizedBox(height: 4),
        Text(
          l10n.advertisePlacementsTitle,
          style: const TextStyle(color: _navy, fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.advertisePlacementsSubtitle,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
        ),
        const SizedBox(height: 20),
        ...placements.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(padding: const EdgeInsets.all(16), color: p.accentBg, child: p.mockup),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 24, height: 4, decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(2))),
                        const SizedBox(height: 8),
                        Text(p.label, style: const TextStyle(color: _navy, fontWeight: FontWeight.w900, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(p.sub, style: TextStyle(color: p.accent, fontWeight: FontWeight.w600, fontSize: 12)),
                        const SizedBox(height: 8),
                        Text(p.desc, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BrandMessageSection extends StatelessWidget {
  const BrandMessageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = [
      (icon: '🖼️', title: l10n.advertiseBrandCard1Title, desc: l10n.advertiseBrandCard1Desc),
      (icon: '💬', title: l10n.advertiseBrandCard2Title, desc: l10n.advertiseBrandCard2Desc),
      (icon: '⭐', title: l10n.advertiseBrandCard3Title, desc: l10n.advertiseBrandCard3Desc),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionEyebrow(l10n.advertiseBrandEyebrow),
        const SizedBox(height: 4),
        Text(
          l10n.advertiseBrandTitle,
          style: const TextStyle(color: _navy, fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.advertiseBrandSubtitle,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 16),
        Row(
          children: cards
              .map(
                (c) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(c.icon, style: const TextStyle(fontSize: 22)),
                          const SizedBox(height: 6),
                          Text(
                            c.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _navy, fontWeight: FontWeight.w900, fontSize: 11),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            c.desc,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 9, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class TargetAudienceSection extends StatelessWidget {
  const TargetAudienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = [
      l10n.advertiseAudienceCat1,
      l10n.advertiseAudienceCat2,
      l10n.advertiseAudienceCat3,
      l10n.advertiseAudienceCat4,
      l10n.advertiseAudienceCat5,
      l10n.advertiseAudienceCat6,
      l10n.advertiseAudienceCat7,
      l10n.advertiseAudienceCat8,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionEyebrow(l10n.advertiseAudienceEyebrow),
          const SizedBox(height: 4),
          Text(
            l10n.advertiseAudienceTitle,
            style: const TextStyle(color: _navy, fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.advertiseAudienceHighlight,
            style: const TextStyle(color: _green, fontWeight: FontWeight.w900, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.advertiseAudienceDesc,
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.4,
            children: categories
                .map(
                  (c) => Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F4F3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(c, style: const TextStyle(fontSize: 11)),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class EmotionalSection extends StatelessWidget {
  const EmotionalSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 192,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(kAdvertiseFlockImage, fit: BoxFit.cover),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [_navy, Color(0xB3222B33), Color(0x4D222B33)],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.advertiseEmotionalTitleLine1,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, height: 1.3),
                    ),
                    Text(
                      l10n.advertiseEmotionalTitleAccent,
                      style: const TextStyle(color: _green, fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.advertiseEmotionalDesc1,
                      style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11, height: 1.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.advertiseEmotionalDesc2,
                      style: const TextStyle(color: Color(0x80FFFFFF), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FinalCtaSection extends StatelessWidget {
  final VoidCallback onChatTap;
  const FinalCtaSection({super.key, required this.onChatTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.chat_bubble_rounded, color: _green, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.advertiseCtaTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.advertiseCtaDesc,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11, height: 1.6),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onChatTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              icon: const Icon(Icons.chat_bubble_rounded, size: 20),
              label: Text(
                l10n.advertiseCtaButton,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.advertiseCtaDisclaimer,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0x4DFFFFFF), fontSize: 9),
          ),
        ],
      ),
    );
  }
}
