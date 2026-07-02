package com.ozkankarakoc.adaptive_native_ui

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** AdaptiveNativeUiPlugin */
class AdaptiveNativeUiPlugin: FlutterPlugin {
  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    // Android uses Material Design widgets directly in Dart
    // No platform views needed for Android
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
  }
}
