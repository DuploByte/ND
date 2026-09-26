import 'package:client_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no Windows a entrada é a gestão', (tester) async {
    await tester.pumpWidget(const NDApp());
    expect(find.text('Gestão'), findsOneWidget);
    expect(find.text('Agenda da clínica'), findsOneWidget);
    expect(find.text('Marcar consulta'), findsNothing);
  });
}
