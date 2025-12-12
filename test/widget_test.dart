import 'package:flutter_test/flutter_test.dart';

// This imports your main.dart file.
// Make sure 'sentryafrica_app' matches your project name exactly.
import 'package:sentryafrica_app/main.dart';

void main() {
  testWidgets('Login screen loads correctly', (WidgetTester tester) async {
    // 1. Build our app and trigger a frame.
    // We use SentryAfricaApp() instead of MyApp()
    await tester.pumpWidget(const SentryAfricaApp());

    // 2. Verify that the title "SentryAfrica" is present.
    expect(find.text('SentryAfrica'), findsOneWidget);

    // 3. Verify that the "Login" button is present.
    expect(find.text('Login'), findsOneWidget);
  });
}
