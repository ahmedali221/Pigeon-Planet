import 'dart:async';
import 'package:flutter/material.dart';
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
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (widget.banners.isEmpty || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % widget.banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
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
                              )
                            : Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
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
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                banner['label'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(color: Colors.black45, blurRadius: 4),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                banner['sub'] as String,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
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

class _HeroBannerVideo extends StatefulWidget {
  final String url;
  final bool isActive;
  final Color fallbackColor;

  const _HeroBannerVideo({
    required this.url,
    required this.isActive,
    required this.fallbackColor,
  });

  @override
  State<_HeroBannerVideo> createState() => _HeroBannerVideoState();
}

class _HeroBannerVideoState extends State<_HeroBannerVideo> {
  VideoPlayerController? _controller;
  bool _isInitializing = false;
  bool _playWhenReady = false;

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
    }
  }

  Future<void> _init({bool playWhenReady = false}) async {
    if (widget.url.isEmpty || _isInitializing) return;
    _isInitializing = true;
    _playWhenReady = _playWhenReady || playWhenReady;
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await ctrl.initialize();
      ctrl.setLooping(true);
      if (_playWhenReady && widget.isActive) {
        await ctrl.play();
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

  Future<void> _togglePlayback() async {
    final ctrl = _controller;
    if (ctrl == null) {
      await _init(playWhenReady: true);
      return;
    }

    if (ctrl.value.isPlaying) {
      await ctrl.pause();
    } else {
      await ctrl.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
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
