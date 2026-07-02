import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

/// Controller for programmatic interaction with an [IOS26NativeSearchBar].
///
/// Attach it via [IOS26NativeSearchBar.controller] to set the query text or
/// move focus from code:
///
/// ```dart
/// final controller = IOS26NativeSearchBarController();
///
/// IOS26NativeSearchBar(
///   controller: controller,
///   onQueryChanged: (query) => print(query),
/// );
///
/// // Later:
/// controller.setText('flutter');
/// controller.focus();
/// ```
class IOS26NativeSearchBarController {
  MethodChannel? _channel;

  bool get isAttached => _channel != null;

  /// Replace the current query text.
  Future<void> setText(String text) async {
    await _channel?.invokeMethod('setText', {'text': text});
  }

  /// Clear the current query text.
  Future<void> clear() => setText('');

  /// Give keyboard focus to the search field.
  Future<void> focus() async {
    await _channel?.invokeMethod('focus');
  }

  /// Remove keyboard focus from the search field.
  Future<void> unfocus() async {
    await _channel?.invokeMethod('unfocus');
  }
}

/// Native iOS search bar rendered with UISearchBar.
///
/// Unlike the removed experimental `IOS26NativeSearchTabBar`, this widget is
/// embedded in the Flutter view hierarchy as a regular platform view. It never
/// replaces the root view controller, so Flutter navigation, state management
/// and hot reload all keep working normally.
///
/// On iOS 26+ the system renders the field with the Liquid Glass design; on
/// older iOS versions it falls back to the classic UISearchBar look. On
/// non-iOS platforms a [CupertinoSearchTextField] is used.
///
/// For a search *tab*, combine this widget with an
/// `AdaptiveNavigationDestination(isSearch: true)` in `AdaptiveScaffold` /
/// `AdaptiveBottomNavigationBar`: the native tab bar shows the system search
/// tab, and when it is selected you show a page containing this search bar.
class IOS26NativeSearchBar extends StatefulWidget {
  const IOS26NativeSearchBar({
    super.key,
    this.placeholder = 'Search',
    this.initialText,
    this.controller,
    this.onQueryChanged,
    this.onSubmitted,
    this.onCancelled,
    this.onFocusChanged,
    this.tint,
    this.enabled = true,
    this.height = 56.0,
  });

  /// Placeholder shown while the field is empty.
  final String placeholder;

  /// Initial query text.
  final String? initialText;

  /// Optional controller for programmatic text/focus changes.
  final IOS26NativeSearchBarController? controller;

  /// Called whenever the query text changes.
  final ValueChanged<String>? onQueryChanged;

  /// Called when the user taps the keyboard search button.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user taps the cancel button.
  final VoidCallback? onCancelled;

  /// Called when the field gains or loses keyboard focus.
  final ValueChanged<bool>? onFocusChanged;

  /// Tint color for the cursor and cancel button.
  final Color? tint;

  /// Whether the field accepts input.
  final bool enabled;

  /// Height reserved for the native view.
  final double height;

  @override
  State<IOS26NativeSearchBar> createState() => _IOS26NativeSearchBarState();
}

class _IOS26NativeSearchBarState extends State<IOS26NativeSearchBar> {
  MethodChannel? _channel;
  TextEditingController? _fallbackController;
  String? _lastPlaceholder;
  int? _lastTint;
  bool? _lastEnabled;
  bool? _lastIsDark;

  bool get _useNativeView => !kIsWeb && Platform.isIOS;

  bool get _isDark =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark;

  Color? get _effectiveTint =>
      widget.tint ?? CupertinoTheme.of(context).primaryColor;

  @override
  void didUpdateWidget(covariant IOS26NativeSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._channel = null;
      widget.controller?._channel = _channel;
    }
    _syncPropsToNativeIfNeeded();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPropsToNativeIfNeeded();
  }

  @override
  void dispose() {
    widget.controller?._channel = null;
    _channel?.setMethodCallHandler(null);
    _fallbackController?.dispose();
    super.dispose();
  }

  int _colorToARGB(Color color) {
    Color resolvedColor = color;
    if (color is CupertinoDynamicColor) {
      final brightness = MediaQuery.platformBrightnessOf(context);
      resolvedColor = brightness == Brightness.dark
          ? color.darkColor
          : color.color;
    }

    return ((resolvedColor.a * 255.0).round() & 0xff) << 24 |
        ((resolvedColor.r * 255.0).round() & 0xff) << 16 |
        ((resolvedColor.g * 255.0).round() & 0xff) << 8 |
        ((resolvedColor.b * 255.0).round() & 0xff);
  }

  @override
  Widget build(BuildContext context) {
    if (_useNativeView) {
      final creationParams = <String, dynamic>{
        'placeholder': widget.placeholder,
        if (widget.initialText != null) 'text': widget.initialText,
        'enabled': widget.enabled,
        'isDark': _isDark,
        if (_effectiveTint != null) 'tint': _colorToARGB(_effectiveTint!),
      };

      return SizedBox(
        height: widget.height,
        child: UiKitView(
          viewType: 'adaptive_native_ui/ios26_search_bar',
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: _onCreated,
          gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
            Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
          },
        ),
      );
    }

    // Fallback for non-iOS platforms.
    _fallbackController ??= TextEditingController(text: widget.initialText);
    return SizedBox(
      height: widget.height,
      child: Center(
        child: CupertinoSearchTextField(
          controller: _fallbackController,
          placeholder: widget.placeholder,
          enabled: widget.enabled,
          onChanged: widget.onQueryChanged,
          onSubmitted: widget.onSubmitted,
        ),
      ),
    );
  }

  void _onCreated(int id) {
    final ch = MethodChannel('adaptive_native_ui/ios26_search_bar_$id');
    _channel = ch;
    ch.setMethodCallHandler(_onMethodCall);
    widget.controller?._channel = ch;
    _lastPlaceholder = widget.placeholder;
    _lastTint = _effectiveTint != null ? _colorToARGB(_effectiveTint!) : null;
    _lastEnabled = widget.enabled;
    _lastIsDark = _isDark;
  }

  Future<dynamic> _onMethodCall(MethodCall call) async {
    final args = call.arguments as Map?;
    switch (call.method) {
      case 'onQueryChanged':
        widget.onQueryChanged?.call((args?['query'] as String?) ?? '');
      case 'onSubmitted':
        widget.onSubmitted?.call((args?['query'] as String?) ?? '');
      case 'onCancelled':
        widget.onCancelled?.call();
      case 'onFocusChanged':
        widget.onFocusChanged?.call((args?['focused'] as bool?) ?? false);
    }
    return null;
  }

  Future<void> _syncPropsToNativeIfNeeded() async {
    final ch = _channel;
    if (ch == null) return;

    if (_lastPlaceholder != widget.placeholder) {
      await ch.invokeMethod('setPlaceholder', {
        'placeholder': widget.placeholder,
      });
      _lastPlaceholder = widget.placeholder;
    }

    final tint = _effectiveTint != null ? _colorToARGB(_effectiveTint!) : null;
    if (_lastTint != tint && tint != null) {
      await ch.invokeMethod('setTint', {'color': tint});
      _lastTint = tint;
    }

    if (_lastEnabled != widget.enabled) {
      await ch.invokeMethod('setEnabled', {'enabled': widget.enabled});
      _lastEnabled = widget.enabled;
    }

    final isDark = _isDark;
    if (_lastIsDark != isDark) {
      await ch.invokeMethod('setBrightness', {'isDark': isDark});
      _lastIsDark = isDark;
    }
  }
}
