import 'dart:io';

import 'package:expense_tracker/data/hive_adapters.dart';
import 'package:expense_tracker/data/list_repository.dart';
import 'package:expense_tracker/data/models/list_item.dart';
import 'package:expense_tracker/data/models/shopping_list.dart';
import 'package:expense_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  late Directory testDirectory;
  late ListRepository repository;

  setUp(() async {
    await initializeDateFormatting('en_IN');
    testDirectory = await Directory.systemTemp.createTemp('tokri_test_');
    Hive.init(testDirectory.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ShoppingListAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ListItemAdapter());
    }
    repository = ListRepository(
      listsBox: await Hive.openBox<ShoppingList>('shopping_lists'),
      itemsBox: await Hive.openBox<ListItem>('list_items'),
    );
  });

  tearDown(() async {
    repository.dispose();
    await Hive.close();
    await testDirectory.delete(recursive: true);
  });

  testWidgets('creates a list, records purchases and updates Home',
      (tester) async {
    await tester.pumpWidget(MyApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Your tokri is empty'), findsOneWidget);
    expect(find.textContaining('Spent today:'), findsNothing);
    await tester.tap(find.text('Create your first list'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('create-list-name')),
      'Grocery',
    );
    await _addItem(
      tester,
      'Milk',
      quantity: '2',
      unit: 'L',
      expectedPrice: '500',
    );
    await _addItem(tester, 'Bread');

    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('save-list-button')))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('save-list-button')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grocery'), findsOneWidget);
    expect(find.text('2 of 2 left'), findsOneWidget);

    await tester.tap(find.text('Start shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);

    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('shopping-quantity-input')),
      '3',
    );
    await tester.enterText(
      find.byKey(const Key('shopping-expected-price-input')),
      '550',
    );
    await tester.enterText(
      find.byKey(const Key('shopping-final-price-input')),
      '540',
    );
    await tester.tap(find.byKey(const Key('save-price-button')));
    await tester.pumpAndSettle();
    final boughtMilk =
        repository.allItems.singleWhere((item) => item.name == 'Milk');
    expect(boughtMilk.expectedPrice, 550);
    expect(boughtMilk.price, 540);
    expect(boughtMilk.quantity, 3);
    expect(boughtMilk.unit, 'L');

    expect(find.text('Bread'), findsOneWidget);
    final bread =
        repository.allItems.singleWhere((item) => item.name == 'Bread');
    final breadDismissible = find.byKey(ValueKey(bread.id));
    expect(
      tester.widget<Dismissible>(breadDismissible).direction,
      DismissDirection.startToEnd,
    );
    await tester.drag(breadDismissible, const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('All done!'), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.byKey(Key('skipped-item-${bread.id}')), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.textContaining('Spent today: ₹540'), findsOneWidget);

    await tester.tap(find.text('Grocery'));
    await tester.pumpAndSettle();
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Bought items'), findsOneWidget);
    expect(find.text('Skipped items'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
    expect(find.text('₹540'), findsOneWidget);
    expect(find.text('Qty: 3 L'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new-list-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('create-list-name')),
      'Restock',
    );
    await tester.tap(find.byKey(const Key('write-list-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new-item-name')), 'Mil');
    await tester.pump();
    expect(find.byKey(const Key('previous-item-suggestion')), findsOneWidget);
    await tester.tap(find.byKey(const Key('previous-item-suggestion')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('new-item-name')))
          .controller!
          .text,
      'Milk',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('new-item-expected-price')))
          .controller!
          .text,
      '540.0',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('new-item-quantity')))
          .controller!
          .text,
      '3',
    );
  });

  testWidgets('home button asks before discarding an unfinished list',
      (tester) async {
    await tester.pumpWidget(MyApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create your first list'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('create-list-name')),
      'Weekend shop',
    );
    await tester.tap(find.byKey(const Key('home-button')));
    await tester.pumpAndSettle();

    expect(find.text('Discard this list?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Create List'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Your tokri is empty'), findsOneWidget);
  });

  testWidgets('dark mode setting stays in sync and can be toggled off',
      (tester) async {
    await tester.pumpWidget(MyApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    final switchFinder = find.byKey(const Key('dark-mode-switch'));
    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });
}

Future<void> _addItem(
  WidgetTester tester,
  String name, {
  String quantity = '1',
  String unit = 'count',
  String? expectedPrice,
}) async {
  await tester.tap(find.byKey(const Key('write-list-button')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('new-item-name')), name);
  await tester.enterText(find.byKey(const Key('new-item-quantity')), quantity);
  if (unit != 'count') {
    await tester.tap(find.byKey(const Key('new-item-unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(unit));
    await tester.pumpAndSettle();
  }
  if (expectedPrice != null) {
    await tester.enterText(
      find.byKey(const Key('new-item-expected-price')),
      expectedPrice,
    );
  }
  tester.view.viewInsets = const FakeViewPadding(bottom: 280);
  await tester.pumpAndSettle();
  final addButton = find.byKey(const Key('add-item-button'));
  final buttonBottom = tester.getRect(addButton).bottom;
  final keyboardInset =
      MediaQuery.of(tester.element(addButton)).viewInsets.bottom;
  final keyboardTop =
      tester.view.physicalSize.height / tester.view.devicePixelRatio -
          keyboardInset;
  expect(buttonBottom, lessThanOrEqualTo(keyboardTop));
  await tester.tap(addButton);
  await tester.pumpAndSettle();
  tester.view.resetViewInsets();
  await tester.pumpAndSettle();
}
