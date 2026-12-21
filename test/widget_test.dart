// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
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

    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('0 of 0 completed'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('task-name-input')),
      'Buy groceries',
    );
    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pump();

    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('0 of 1 completed'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('complete-Buy groceries')));
    await tester.pump();

    expect(find.text('1 of 1 completed'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Buy groceries'), findsNothing);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('0 of 0 completed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('account-tab-icon')));
    await tester.pumpAndSettle();
    expect(find.text('Manage your account'), findsOneWidget);

    await tester.tap(find.byKey(const Key('expenses-tab-icon')));
    await tester.pumpAndSettle();
    expect(find.text('Expense tracking'), findsOneWidget);
  });
}
