import 'package:client_app/estado/cliente_estado.dart';
import 'package:client_app/main.dart';
import 'package:client_app/models/conta_cliente.dart';
import 'package:client_app/screens/area_cliente.dart';
import 'package:client_app/screens/gestao/gestao_screen.dart';
import 'package:client_app/widgets/barra.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a janela abre no logo, no nome e na palavra-passe', (tester) async {
    await tester.pumpWidget(const NDApp());
    await tester.pumpAndSettle();
    expect(find.text('Nature Derme'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Palavra-passe'), findsOneWidget);
    expect(find.text('Iniciar sessão'), findsNothing);
    expect(find.text('Teste local do site'), findsNothing);
  });

  testWidgets('a primeira página cabe num telemóvel', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const NDApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Palavra-passe'), findsOneWidget);
  });

  testWidgets('a raiz fica no login mesmo com sessão de cliente', (tester) async {
    ClienteEstado.instancia.definir(
      const ContaCliente(
        id: 1,
        nome: 'Cliente',
        email: 'cliente@c.pt',
        telefone: '910000002',
        gestor: false,
      ),
    );
    addTearDown(() => ClienteEstado.instancia.definir(null));
    await tester.pumpWidget(const NDApp());
    await tester.pumpAndSettle();
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Palavra-passe'), findsOneWidget);
    expect(find.text('Olá, Cliente'), findsNothing);
  });

  testWidgets('a gestão abre no painel com o menu', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: GestaoScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Painel'), findsWidgets);
    expect(find.text('Marcações'), findsOneWidget);
    expect(find.text('Profissionais'), findsOneWidget);
    expect(find.text('Serviços'), findsOneWidget);
    expect(find.text('Horários'), findsOneWidget);
    expect(find.text('Lembretes'), findsOneWidget);
    expect(find.text('Emails da gestão'), findsOneWidget);
    expect(find.text('Site e domínio'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Aparência'), 80);
    expect(find.text('Aparência'), findsOneWidget);
    expect(find.text('Nature Derme'), findsWidgets);
    expect(find.text('gestão'), findsOneWidget);
    expect(find.byTooltip('Menu'), findsNothing);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('o cliente abre no painel sem secções de gestão', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: AreaCliente(nome: 'Cliente', pagina: SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Painel'), findsWidgets);
    expect(find.text('Local da empresa'), findsOneWidget);
    expect(find.text('Efetuar marcação'), findsOneWidget);
    expect(find.text('Marcações'), findsOneWidget);
    expect(find.text('Aparência'), findsOneWidget);
    expect(find.text('cliente'), findsOneWidget);
    expect(find.text('Olá, Cliente'), findsOneWidget);
    expect(find.text('Profissionais'), findsNothing);
    expect(find.text('Serviços'), findsNothing);
    expect(find.text('Horários'), findsNothing);
    expect(find.text('Lembretes'), findsNothing);
    expect(find.text('Emails da gestão'), findsNothing);
    expect(find.text('Site e domínio'), findsNothing);
    expect(find.text('gestão'), findsNothing);
  });

  testWidgets('no telemóvel o menu da gestão abre pelo botão', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: GestaoScreen()));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Menu'), findsOneWidget);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Marcações'), findsWidgets);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('a seta de voltar fica no canto esquerdo', (tester) async {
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
    expect(find.byTooltip('Voltar'), findsOneWidget);
    final titulo = tester.getTopLeft(find.text('Dentro'));
    final seta = tester.getTopLeft(find.byIcon(Icons.arrow_back));
    expect(seta.dx, lessThan(titulo.dx));
    expect(find.text('Dentro'), findsOneWidget);
  });
}
