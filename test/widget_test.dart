// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expense_tracker/main.dart';

void main() {
  testWidgets('adds and completes a task', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome to Tokri'), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(const Key('expenses-tab-icon'))).dx,
      lessThan(
        tester.getCenter(find.byKey(const Key('account-tab-icon'))).dx,
      ),
    );
    await tester.tap(find.byKey(const Key('tokri-tab-icon')));
    await tester.pumpAndSettle();

    expect(find.text('No items yet'), findsOneWidget);
    expect(find.text('0 of 0 completed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-add-item-button')));
    await tester.pumpAndSettle();

    expect(find.text('Write a list'), findsNWidgets(2));
    final sheetTitle = find.text('Write a list').last;
    final sheetTopBeforeKeyboard = tester.getTopLeft(sheetTitle).dy;
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(sheetTitle).dy,
      lessThan(sheetTopBeforeKeyboard),
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    final nameField = tester.widget<CupertinoTextField>(
      find.byKey(const Key('store-item-name-input')),
    );
    final resolvedInputColor = CupertinoDynamicColor.resolve(
      nameField.style!.color!,
      tester.element(find.byKey(const Key('store-item-name-input'))),
    );
    expect(resolvedInputColor.computeLuminance(), lessThan(0.5));
    final descriptionField = tester.widget<CupertinoTextField>(
      find.byKey(const Key('store-item-description-input')),
    );
    expect(descriptionField.minLines, 2);
    expect(descriptionField.maxLines, 2);
    expect(descriptionField.textAlignVertical, TextAlignVertical.top);
    await tester.enterText(
      find.byKey(const Key('store-item-name-input')),
      'Apples',
    );
    await tester.enterText(
      find.byKey(const Key('store-item-description-input')),
      'Green apples',
    );
    await tester.enterText(
      find.byKey(const Key('store-item-quantity-input')),
      '1kg',
    );
    await tester.enterText(
      find.byKey(const Key('store-item-price-input')),
      '2.50',
    );
    await tester.tap(find.byKey(const Key('save-store-item-button')));
    await tester.pumpAndSettle();

    expect(find.text('Apples'), findsOneWidget);
    expect(find.text('Green apples'), findsOneWidget);
    expect(find.text('Qty: 1kg'), findsOneWidget);
    expect(find.text('Price: 2.50'), findsOneWidget);
    expect(find.text('0 of 1 completed'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('complete-Apples')));
    await tester.pumpAndSettle();

    expect(find.text('1 of 1 completed'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Not found'), findsOneWidget);
    expect(find.text('Apples'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('complete-Apples')));
    await tester.pumpAndSettle();
    expect(find.text('Brought'), findsOneWidget);
    expect(find.text('1 of 1 completed'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Not found'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Apples'), findsNothing);
    expect(find.text('No items yet'), findsOneWidget);
    expect(find.text('0 of 0 completed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('account-tab-icon')));
    await tester.pumpAndSettle();
    expect(find.text('Manage your account'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-item')));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    final darkModeSwitch = find.byKey(const Key('dark-mode-switch'));
    expect(tester.widget<CupertinoSwitch>(darkModeSwitch).value, isFalse);
    final modeLabel = find.text('Dark mode');
    final lightTextColor = CupertinoDynamicColor.resolve(
      tester.widget<Text>(modeLabel).style!.color!,
      tester.element(modeLabel),
    );
    expect(lightTextColor.computeLuminance(), lessThan(0.5));
    await tester.tap(darkModeSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(darkModeSwitch).value, isTrue);
    expect(find.text('On'), findsOneWidget);
    final darkTextColor = CupertinoDynamicColor.resolve(
      tester.widget<Text>(modeLabel).style!.color!,
      tester.element(modeLabel),
    );
    expect(darkTextColor.computeLuminance(), greaterThan(0.5));
    await tester.tap(darkModeSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(darkModeSwitch).value, isFalse);

    await tester.tap(find.byKey(const Key('expenses-tab-icon')));
    await tester.pumpAndSettle();
    expect(find.text('Expense tracking'), findsOneWidget);
  });
}
