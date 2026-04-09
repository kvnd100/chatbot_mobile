import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chatbot_mobile/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChatbotApp()));
    await tester.pumpAndSettle();
    // Should land on the login screen
    expect(find.text('Sign in'), findsOneWidget);
  });
}
