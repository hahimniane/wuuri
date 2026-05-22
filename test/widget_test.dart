import 'package:flutter_test/flutter_test.dart';
import 'package:wuuri/app/app.dart';

void main() {
  testWidgets('renders onboarding flow', (tester) async {
    await tester.pumpWidget(const WuuriRoot());

    expect(find.text('Wuuri'), findsOneWidget);
    expect(find.textContaining('Community wealth'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
