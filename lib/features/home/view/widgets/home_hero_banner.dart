import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:video_player/video_player.dart';
import '../../../../../core/constants/app_colors.dart';

class HomeHeroBanner extends StatefulWidget {
  final List<Map<String, dynamic>> banners;

  const HomeHeroBanner({super.key, required this.banners});

  @override
  State<HomeHeroBanner> createState() => _HomeHeroBannerState();
}

class _HomeHeroBannerState extends State<HomeHeroBanner> {
  int _currentPage = 0;
  final _pageController = PageController();
  late final Timer _timer;
  bool _videoPlaying = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      // A playing video drives its own advance via [_advanceToNext] once it
      // finishes — the periodic tick must not cut it off mid-playback.
      if (_videoPlaying) return;
      if (widget.banners.isEmpty || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % widget.banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void _advanceToNext() {
    if (widget.banners.isEmpty || !_pageController.hasClients) return;
    final next = (_currentPage + 1) % widget.banners.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        Container(
          height: 190,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemCount: widget.banners.length,
              itemBuilder: (context, i) {
                final banner = widget.banners[i];
                final imageUrl = banner['imageUrl'] as String? ?? '';
                final isVideo = banner['isVideo'] as bool? ?? false;
                return Container(
                  decoration: BoxDecoration(
                    color: Color(banner['color'] as int),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: isVideo
                            ? _HeroBannerVideo(
                                url: imageUrl,
                                isActive: i == _currentPage,
                                fallbackColor: Color(banner['color'] as int),
                                onPlayingChanged: (playing) =>
                                    setState(() => _videoPlaying = playing),
                                onEnded: _advanceToNext,
                              )
                            : CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => Container(
                                  color: Color(banner['color'] as int),
                                ),
                              ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Container(
                            height: 90,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.55),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 14,
                        right: 16,
                        child: IgnorePointer(
                          child: _BannerTextOverlay(
                            // Brightness sampling only makes sense for a
                            // static image; video banners keep the original
                            // fixed white text.
                            imageUrl: isVideo ? '' : imageUrl,
                            label: banner['label'] as String,
                            sub: banner['sub'] as String,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.banners.length, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentPage == i ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentPage == i ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Renders the banner's title/subtitle in a color that contrasts with the
/// banner image behind it, instead of a fixed white.
///
/// The image's average brightness is sampled once per image URL via
/// [PaletteGenerator] and cached in-memory for the lifetime of the app, so
/// paging through banners or rebuilding this widget never re-triggers the
/// sampling for an image already measured. While a newly-seen image is still
/// being sampled, the text falls back to the original white style (safe
/// default on the common case of a photo banner), then cross-fades into the
/// resolved color once ready.
class _BannerTextOverlay extends StatefulWidget {
  final String imageUrl;
  final String label;
  final String sub;

  const _BannerTextOverlay({
    required this.imageUrl,
    required this.label,
    required this.sub,
  });

  @override
  State<_BannerTextOverlay> createState() => _BannerTextOverlayState();
}

class _BannerTextOverlayState extends State<_BannerTextOverlay> {
  /// imageUrl -> "is the banner image bright enough to need dark text".
  /// Shared across every instance of this widget (static), so switching
  /// tabs or scrolling the banner never re-samples an image we've already
  /// measured.
  static final Map<String, bool> _brightBackgroundCache = {};

  // Luminance is 0.0 (black) .. 1.0 (white); above this the background
  // reads as "light", so it needs dark text instead of white.
  static const double _brightnessThreshold = 0.5;

  // Null while sampling is pending (or was never applicable, e.g. video
  // banners) — the build() method treats that the same as "dark
  // background" so the banner keeps today's white text until proven
  // otherwise.
  bool? _isBrightBackground;

  @override
  void initState() {
    super.initState();
    _isBrightBackground = _brightBackgroundCache[widget.imageUrl];
    if (_isBrightBackground == null && widget.imageUrl.isNotEmpty) {
      _measureBrightness(widget.imageUrl);
    }
  }

  @override
  void didUpdateWidget(_BannerTextOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl == widget.imageUrl) return;

    final cached = _brightBackgroundCache[widget.imageUrl];
    if (cached != null) {
      _isBrightBackground = cached;
    } else {
      _isBrightBackground = null;
      if (widget.imageUrl.isNotEmpty) _measureBrightness(widget.imageUrl);
    }
  }

  Future<void> _measureBrightness(String url) async {
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        CachedNetworkImageProvider(url),
        // No filters: the default filter drops near-white/near-black
        // swatches, which is right for picking an accent color but would
        // throw off a brightness read on exactly the images that matter
        // most here (near-white or near-black banners).
        filters: const <PaletteFilter>[],
      );
      final isBright = _averageLuminance(palette) > _brightnessThreshold;
      _brightBackgroundCache[url] = isBright;
      if (mounted && widget.imageUrl == url) {
        setState(() => _isBrightBackground = isBright);
      }
    } catch (_) {
      // Network hiccup or a non-image URL slipped through: leave the cache
      // unset (so a later rebuild can retry) and keep the default white
      // text rather than failing the banner.
    }
  }

  /// Population-weighted average luminance across the sampled palette, as a
  /// stand-in for the image's overall brightness.
  double _averageLuminance(PaletteGenerator palette) {
    final swatches = palette.paletteColors;
    if (swatches.isEmpty) return 0; // unknown -> assume dark, keep white text

    final totalPopulation = swatches.fold<int>(0, (sum, c) => sum + c.population);
    if (totalPopulation <= 0) {
      final sum = swatches.fold<double>(0, (s, c) => s + c.color.computeLuminance());
      return sum / swatches.length;
    }

    final weightedSum = swatches.fold<double>(
      0,
      (sum, c) => sum + c.color.computeLuminance() * c.population,
    );
    return weightedSum / totalPopulation;
  }

  @override
  Widget build(BuildContext context) {
    final isBright = _isBrightBackground ?? false;
    final textColor = isBright ? AppColors.textPrimary : Colors.white;
    // White text sits on a photo and needs a dark shadow to stay legible;
    // dark text sits on a light/bright banner and needs a light shadow
    // instead, which also helps on the medium-brightness images right
    // around the threshold.
    final shadow = Shadow(
      color: isBright ? Colors.white70 : Colors.black45,
      blurRadius: 4,
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Column(
        key: ValueKey<bool>(isBright),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            widget.label,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              shadows: [shadow],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.sub,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBannerVideo extends StatefulWidget {
  final String url;
  final bool isActive;
  final Color fallbackColor;
  final ValueChanged<bool>? onPlayingChanged;
  final VoidCallback? onEnded;

  const _HeroBannerVideo({
    required this.url,
    required this.isActive,
    required this.fallbackColor,
    this.onPlayingChanged,
    this.onEnded,
  });

  @override
  State<_HeroBannerVideo> createState() => _HeroBannerVideoState();
}

class _HeroBannerVideoState extends State<_HeroBannerVideo> {
  VideoPlayerController? _controller;
  bool _isInitializing = false;
  bool _playWhenReady = false;
  bool _endedNotified = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _init();
  }

  @override
  void didUpdateWidget(_HeroBannerVideo old) {
    super.didUpdateWidget(old);
    if (widget.isActive && _controller == null) {
      _init();
    } else if (!widget.isActive && _controller != null) {
      _controller?.pause();
      // didUpdateWidget runs synchronously while the framework is still
      // updating the tree — notifying the parent here would call its
      // setState mid-build ("setState() or markNeedsBuild() called during
      // build"). Defer to the next frame instead.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPlayingChanged?.call(false);
      });
    }
  }

  Future<void> _init({bool playWhenReady = false}) async {
    if (widget.url.isEmpty || _isInitializing) return;
    _isInitializing = true;
    _playWhenReady = _playWhenReady || playWhenReady;
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await ctrl.initialize();
      // Looping would never let the auto-advance resume — the swipe
      // carousel needs an actual end to detect and move on from.
      ctrl.setLooping(false);
      ctrl.addListener(_onTick);
      if (_playWhenReady && widget.isActive) {
        await ctrl.play();
        widget.onPlayingChanged?.call(true);
      }
      if (mounted) {
        setState(() {
          _controller = ctrl;
          _isInitializing = false;
          _playWhenReady = false;
        });
      } else {
        ctrl.dispose();
      }
    } catch (_) {
      ctrl.dispose();
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  void _onTick() {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    final v = ctrl.value;
    final atEnd = !v.isPlaying &&
        v.duration > Duration.zero &&
        v.position >= v.duration;
    if (atEnd && !_endedNotified) {
      _endedNotified = true;
      widget.onPlayingChanged?.call(false);
      widget.onEnded?.call();
    }
  }

  Future<void> _togglePlayback() async {
    final ctrl = _controller;
    if (ctrl == null) {
      await _init(playWhenReady: true);
      return;
    }

    if (ctrl.value.isPlaying) {
      await ctrl.pause();
      widget.onPlayingChanged?.call(false);
    } else {
      if (ctrl.value.position >= ctrl.value.duration) {
        await ctrl.seekTo(Duration.zero);
      }
      _endedNotified = false;
      await ctrl.play();
      widget.onPlayingChanged?.call(true);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      return Container(color: widget.fallbackColor);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePlayback,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: ctrl.value.size.width,
              height: ctrl.value.size.height,
              child: VideoPlayer(ctrl),
            ),
          ),
          if (!ctrl.value.isPlaying)
            Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
