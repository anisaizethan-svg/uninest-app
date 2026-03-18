import 'package:flutter_test/flutter_test.dart';
import 'package:uni_nest_app/app.dart';

void main() {
  testWidgets('UniNest splash screen renders', (tester) async {
    await tester.pumpWidget(const UniNestRoot());

    expect(find.text('UniNest'), findsWidgets);
    expect(find.text('Student housing made simple'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(
      find.text('Find student housing and roommates with confidence'),
      findsOneWidget,
    );
  });
}
