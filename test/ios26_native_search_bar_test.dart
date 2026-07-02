import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_native_ui/adaptive_native_ui.dart';

void main() {
  group('IOS26NativeSearchBar', () {
    testWidgets('renders fallback search field on non-iOS platforms', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CupertinoApp(
          home: CupertinoPageScaffold(
            child: IOS26NativeSearchBar(placeholder: 'Search widgets'),
          ),
        ),
      );

      expect(find.byType(IOS26NativeSearchBar), findsOneWidget);
      expect(find.byType(CupertinoSearchTextField), findsOneWidget);
    });

    testWidgets('shows initial text in fallback field', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const CupertinoApp(
          home: CupertinoPageScaffold(
            child: IOS26NativeSearchBar(initialText: 'flutter'),
          ),
        ),
      );

      expect(find.text('flutter'), findsOneWidget);
    });

    testWidgets('calls onQueryChanged when text is entered', (
      WidgetTester tester,
    ) async {
      String? query;

      await tester.pumpWidget(
        CupertinoApp(
          home: CupertinoPageScaffold(
            child: IOS26NativeSearchBar(
              onQueryChanged: (value) => query = value,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(CupertinoSearchTextField), 'button');
      await tester.pump();

      expect(query, 'button');
    });

    testWidgets('calls onSubmitted when text is submitted', (
      WidgetTester tester,
    ) async {
      String? submitted;

      await tester.pumpWidget(
        CupertinoApp(
          home: CupertinoPageScaffold(
            child: IOS26NativeSearchBar(
              onSubmitted: (value) => submitted = value,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(CupertinoSearchTextField), 'card');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(submitted, 'card');
    });

    testWidgets('respects custom height', (WidgetTester tester) async {
      await tester.pumpWidget(
        const CupertinoApp(
          home: CupertinoPageScaffold(
            child: Center(child: IOS26NativeSearchBar(height: 72)),
          ),
        ),
      );

      final size = tester.getSize(find.byType(IOS26NativeSearchBar));
      expect(size.height, 72);
    });

    test('controller is detached before a native view attaches', () {
      final controller = IOS26NativeSearchBarController();
      expect(controller.isAttached, isFalse);
    });
  });
}
