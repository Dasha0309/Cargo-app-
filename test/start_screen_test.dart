import 'package:cargo_app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('сан нээгдэхгүй бол алдаа харуулж, дахин оролдоно', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      CargoApp(
        initialize: () async {
          attempts++;
          if (attempts == 1) throw Exception('туршилтын алдаа');
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Өгөгдлийн сан нээж чадсангүй'), findsOneWidget);

    await tester.tap(find.text('Дахин оролдох'));
    await tester.pumpAndSettle();
    expect(find.text('Өгөгдлийн сан бэлэн'), findsOneWidget);
  });
}
