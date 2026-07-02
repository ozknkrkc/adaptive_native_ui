import 'package:flutter/cupertino.dart';
import 'package:adaptive_native_ui/adaptive_native_ui.dart';

/// Demo page for the native iOS search bar.
///
/// The search bar is a regular embedded platform view (UISearchBar), so it
/// works with Flutter navigation, state management and hot reload.
class NativeSearchBarDemoPage extends StatefulWidget {
  const NativeSearchBarDemoPage({super.key});

  @override
  State<NativeSearchBarDemoPage> createState() =>
      _NativeSearchBarDemoPageState();
}

class _NativeSearchBarDemoPageState extends State<NativeSearchBarDemoPage> {
  final _controller = IOS26NativeSearchBarController();

  static const _allItems = [
    'Adaptive Button',
    'Adaptive Switch',
    'Adaptive Slider',
    'Adaptive Checkbox',
    'Adaptive Radio',
    'Adaptive Card',
    'Adaptive Badge',
    'Adaptive Tooltip',
    'Segmented Control',
    'Alert Dialog',
    'Popup Menu',
    'Context Menu',
    'Date Picker',
    'Time Picker',
    'Text Field',
    'Tab View',
    'Native Tab Bar',
    'Native Toolbar',
    'Blur View',
  ];

  String _query = '';
  String? _submitted;
  bool _focused = false;

  List<String> get _filteredItems => _query.isEmpty
      ? _allItems
      : _allItems
            .where((e) => e.toLowerCase().contains(_query.toLowerCase()))
            .toList();

  @override
  Widget build(BuildContext context) {
    final topPadding = PlatformInfo.isIOS ? 130.0 : 16.0;
    final items = _filteredItems;

    return AdaptiveScaffold(
      appBar: AdaptiveAppBar(title: 'Native Search Bar'),
      body: ListView(
        padding: EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          top: topPadding,
          bottom: 16.0,
        ),
        children: [
          IOS26NativeSearchBar(
            placeholder: 'Search widgets',
            controller: _controller,
            onQueryChanged: (query) => setState(() => _query = query),
            onSubmitted: (query) => setState(() => _submitted = query),
            onCancelled: () => setState(() {
              _query = '';
              _submitted = null;
            }),
            onFocusChanged: (focused) => setState(() => _focused = focused),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AdaptiveButton(
                  onPressed: () => _controller.focus(),
                  label: 'Focus',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AdaptiveButton(
                  onPressed: () {
                    _controller.clear();
                    _controller.unfocus();
                    setState(() {
                      _query = '';
                      _submitted = null;
                    });
                  },
                  label: 'Clear',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdaptiveCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Query: $_query'),
                  const SizedBox(height: 4),
                  Text('Submitted: ${_submitted ?? '-'}'),
                  const SizedBox(height: 4),
                  Text('Focused: $_focused'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No results')),
            )
          else
            AdaptiveCard(
              child: Column(
                children: [
                  for (final item in items)
                    AdaptiveListTile(
                      title: Text(item),
                      leading: const Icon(CupertinoIcons.square_grid_2x2),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
