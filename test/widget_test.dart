import 'package:flutter_test/flutter_test.dart';
import 'package:emergency_response_app/main.dart';

void main() {
  testWidgets('App launches and shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const EmergencyResponseApp());
    expect(find.text('RespondX'), findsOneWidget);
  });
}
