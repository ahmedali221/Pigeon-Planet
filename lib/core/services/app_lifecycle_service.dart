import 'dart:async';

import 'package:flutter/widgets.dart';

/// Tracks whether the app is currently shown on screen, independent of the
/// widget tree, so services created via DI (outside any `BuildContext`) can
/// check foreground/background state — e.g. to decide whether to surface an
/// OS notification instead of relying on in-app UI.
class AppLifecycleService with WidgetsBindingObserver {
  final _controller = StreamController<AppLifecycleState>.broadcast();
  AppLifecycleState _state = AppLifecycleState.resumed;

  AppLifecycleState get state => _state;
  bool get isForeground => _state == AppLifecycleState.resumed;
  Stream<AppLifecycleState> get stream => _controller.stream;

  void start() => WidgetsBinding.instance.addObserver(this);

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.close();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _state = state;
    _controller.add(state);
  }
}
