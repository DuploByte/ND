import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/preparar_base.dart' if (dart.library.html) 'data/preparar_base_web.dart';
import 'estado/agenda_estado.dart';
import 'estado/tema_estado.dart';
import 'screens/entrada_admin.dart';
import 'screens/entrada_site.dart';
import 'screens/inicio_screen.dart';
import 'tema.dart';
import 'util/chave_navegador.dart';
import 'util/historico_browser.dart' if (dart.library.html) 'util/historico_browser_web.dart';
import 'util/observador_rotas.dart';
import 'util/url_strategy.dart' if (dart.library.html) 'util/url_strategy_web.dart';

final _historico = HistoricoBrowser();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurarUrl();
  await initializeDateFormatting('pt_PT');
  await TemaEstado.instancia.carregar();
  await prepararBaseDeDados();
  try {
    await AgendaEstado.instancia.iniciar();
  } catch (erro) {
    AgendaEstado.instancia.erroInicial = erro.toString();
  }
  runApp(const NDApp());
}

class NDApp extends StatelessWidget {
  const NDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TemaEstado.instancia,
      builder: (context, _) {
        return MaterialApp(
          title: 'Nature Derme',
          debugShowCheckedModeBanner: false,
          locale: const Locale('pt', 'PT'),
          supportedLocales: const [Locale('pt', 'PT')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: temaNature(Brightness.light),
          darkTheme: temaNature(Brightness.dark),
          themeMode: TemaEstado.instancia.modo,
          navigatorKey: chaveNavegador,
          navigatorObservers: [_historico, observadorRotas],
          onGenerateRoute: _rota,
          onGenerateInitialRoutes: (initialRoute) {
            final nome = initialRoute.isEmpty ? '/' : initialRoute;
            return <Route<dynamic>>[_rota(RouteSettings(name: nome))];
          },
        );
      },
    );
  }
}

Route<dynamic> _rota(RouteSettings settings) {
  final caminho = Uri.parse(settings.name ?? '/').path;
  if (caminho == '/admin') {
    return MaterialPageRoute<void>(settings: settings, builder: (_) => const EntradaAdmin());
  }
  if (caminho == '/clientes') {
    return MaterialPageRoute<void>(settings: settings, builder: (_) => const EntradaCliente());
  }
  return MaterialPageRoute<void>(settings: settings, builder: (_) => const EntradaSite());
}
