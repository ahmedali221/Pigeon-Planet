import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/popup_ad_model.dart';
import '../../model/repositories/app_ads_repository.dart';

/// Wrap a screen's body to show the manager-controlled popup ads for it.
/// Each ad is shown at most once per app session and always has a close
/// button; ad failures never affect the screen underneath.
class PopupAdHost extends StatefulWidget {
  /// Matches the backend screen key: home, auctions, market, results,
  /// clocks, loft.
  final String screen;
  final Widget child;

  const PopupAdHost({super.key, required this.screen, required this.child});

  @override
  State<PopupAdHost> createState() => _PopupAdHostState();
}

class _PopupAdHostState extends State<PopupAdHost> {
  static final Set<int> _shownThisSession = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ads = await sl<AppAdsRepository>().popupAds(widget.screen);
    if (!mounted) return;
    final next = ads.where((ad) => !_shownThisSession.contains(ad.id));
    if (next.isEmpty) return;
    final ad = next.first;
    // Do not pop over another page the user already navigated to.
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _shownThisSession.add(ad.id);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).close,
      barrierColor: Colors.black54,
      pageBuilder: (_, _, _) => _PopupAdView(ad: ad),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PopupAdView extends StatelessWidget {
  final PopupAdModel ad;

  const _PopupAdView({required this.ad});

  Future<void> _open() async {
    final uri = Uri.tryParse(ad.linkUrl);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final fit = ad.size == PopupAdSize.full ? BoxFit.cover : BoxFit.contain;
    final height = switch (ad.size) {
      PopupAdSize.small => media.size.height * 0.16,
      PopupAdSize.half => media.size.height * 0.5,
      PopupAdSize.full => media.size.height,
    };
    final image = GestureDetector(
      onTap: ad.linkUrl.isEmpty ? null : _open,
      child: CachedNetworkImage(
        imageUrl: ad.imageUrl,
        fit: fit,
        width: double.infinity,
        height: height,
        errorWidget: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    final closeButton = Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: AppLocalizations.of(context).close,
        icon: const Icon(Icons.close, color: AppColors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );

    if (ad.size == PopupAdSize.full) {
      return Material(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(child: image),
            PositionedDirectional(
              top: media.padding.top + 8,
              end: 12,
              child: closeButton,
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: Align(
        alignment: ad.size == PopupAdSize.small
            ? Alignment.bottomCenter
            : Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ColoredBox(color: AppColors.white, child: image),
              ),
              PositionedDirectional(top: 6, end: 6, child: closeButton),
            ],
          ),
        ),
      ),
    );
  }
}
