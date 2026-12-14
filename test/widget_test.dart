import 'package:finance_tracker/utils/formatters.dart';
import 'package:finance_tracker/views/dashboard_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('money formatting', () {
    expect(Fmt.money(1500), 'Rs 1,500');
    expect(Fmt.money(-20.5), '-Rs 20.5');
    expect(Fmt.signed(300, income: false), '- Rs 300');
    expect(Fmt.plain(42), '42');
    expect(Fmt.plain(42.75), '42.75');
  });

  testWidgets('balance card shows balance, income and expenses', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BalanceCard(balance: 1500, income: 2000, expense: 500),
        ),
      ),
    );

    expect(find.text('Available balance'), findsOneWidget);
    expect(find.text('Rs 1,500'), findsOneWidget);
    expect(find.text('Rs 2,000'), findsOneWidget);
    expect(find.text('Rs 500'), findsOneWidget);
  });
}
