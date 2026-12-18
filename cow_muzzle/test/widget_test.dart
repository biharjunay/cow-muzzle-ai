import 'package:flutter_test/flutter_test.dart';
import 'package:cow_muzzle/main.dart';

void main() {
  testWidgets('Muzzle ID dashboard and navigation render', (tester) async {
    await tester.pumpWidget(const MuzzleApp());
    expect(find.text('MUZZLE ID'), findsOneWidget);
    expect(find.text('Identify a cow'), findsOneWidget);
    await tester.tap(find.text('My cows').first);
    await tester.pumpAndSettle();
    expect(find.text('Your registered herd'), findsOneWidget);
  });
}
