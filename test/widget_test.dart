import 'package:flutter_test/flutter_test.dart';

// Use a relative path to go up one folder from 'test' and down into 'lib'
import '../lib/main.dart';

void main() {
  testWidgets('App main widget builds successfully', (WidgetTester tester) async {
    // This will now work because 'MyApp' is correctly found via the relative import.
    await tester.pumpWidget(const MyApp());
  });
}