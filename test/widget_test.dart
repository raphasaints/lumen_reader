import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_reader/app/lumen_app.dart';

void main() {
  testWidgets('Lumen Reader opens the empty library', (tester) async {
    await tester.pumpWidget(const LumenApp());

    expect(find.text('Lumen Reader'), findsOneWidget);
    expect(find.text('Sua biblioteca começa aqui'), findsOneWidget);
    expect(find.text('Importar arquivos'), findsOneWidget);
  });
}
