import 'package:client_app/main.dart';
import 'package:client_app/widgets/barra.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no Windows a janela mantém o site online', (tester) async {
    await tester.pumpWidget(const NDApp());
    expect(find.text('Teste local do site'), findsOneWidget);
    expect(find.textContaining('/admin'), findsWidgets);
    expect(find.textContaining('/clientes'), findsWidgets);
    expect(find.text('Marcar consulta'), findsNothing);
  });

  testWidgets('os ecrãs não trazem seta de voltar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: Barra(title: const Text('Dentro')),
                    body: const Text('ecra'),
                  ),
                ),
              );
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsNothing);
    expect(find.text('Dentro'), findsOneWidget);
  });
}
