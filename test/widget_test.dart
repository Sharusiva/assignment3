import 'package:flutter_test/flutter_test.dart';
import 'package:assignment3/main.dart';

void main() {
  testWidgets('WOW Wings home screen test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WowWingsApp());

    expect(find.text('WOW! Wings'), findsOneWidget);
    expect(find.text('Create Order'), findsOneWidget);
    expect(find.text('View Order Plans'), findsOneWidget);
    expect(find.text('Manage Menu'), findsOneWidget);
  });
}