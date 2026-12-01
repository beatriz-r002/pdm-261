import 'package:flutter_test/flutter_test.dart';
import 'package:app_paises_api/main.dart';

void main() {
  testWidgets('Verifica se a tela inicial carrega o título', (WidgetTester tester) async {
    await tester.pumpWidget(const MeuApp());

    expect(find.text('Países das Américas'), findsOneWidget);
  });
}