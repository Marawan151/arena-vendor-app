
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/main.dart';

void main() {
  testWidgets('Vendor app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const VendorApp());

    expect(find.text('Arena Vendor'), findsOneWidget);
  });
}
