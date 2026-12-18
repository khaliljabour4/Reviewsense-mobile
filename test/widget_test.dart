import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:reviewsense_mobile/main.dart';

void main() {
  testWidgets('shows login form and can switch to registration', (tester) async {
    await tester.pumpWidget(const ReviewSenseApp());

    expect(find.text('ReviewSense'), findsOneWidget);
    expect(find.text('WELCOME BACK'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.tap(find.text('New to ReviewSense? Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('GET STARTED'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });
}
