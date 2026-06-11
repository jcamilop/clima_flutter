import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clima_flutter/app.dart';

void main() {
  testWidgets('App should render without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ClimaApp()),
    );
    expect(find.byType(ClimaApp), findsOneWidget);
    // Allow splash screen timer to complete
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
