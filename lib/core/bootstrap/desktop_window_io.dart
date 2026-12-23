import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

void configureDesktopWindow() {
  if (defaultTargetPlatform != TargetPlatform.linux &&
      defaultTargetPlatform != TargetPlatform.windows) {
    return;
  }

  final window = WindowManager.instance.getCurrent();
  if (window == null) {
    throw StateError('Downly desktop window is not available during startup.');
  }

  window.title = 'Downly';
  window.minimumSize = const Size(1100, 720).toNative();
  window.setSize(const Size(1280, 1024).toNative(), false);
}
