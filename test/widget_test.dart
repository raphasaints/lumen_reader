import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_reader/app/lumen_app.dart';

void main() {
  testWidgets('Lumen Reader shows the empty library state', (tester) async {
    await tester.pumpWidget(const LumenApp());
    expect(find.text('Lumen Reader'), findsOneWidget);
    expect(find.text('Sua biblioteca começa aqui'), findsOneWidget);
  });
}
