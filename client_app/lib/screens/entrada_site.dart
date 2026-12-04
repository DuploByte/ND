import 'package:flutter/material.dart';

import '../estado/cliente_estado.dart';
import '../util/navegar.dart' if (dart.library.html) '../util/navegar_web.dart';
import 'conta_cliente_screen.dart';

/// Página inicial do site: pede login e só depois abre a área da conta.
class EntradaSite extends StatefulWidget {
  const EntradaSite({super.key});

  @override
  State<EntradaSite> createState() => _EntradaSiteState();
}

class _EntradaSiteState extends State<EntradaSite> {
  bool _aVerificar = true;
  bool _jaMandou = false;

  @override
  void initState() {
    super.initState();
    _restaurar();
  }

  Future<void> _restaurar() async {
    await ClienteEstado.instancia.restaurar();
    if (mounted) setState(() => _aVerificar = false);
  }

  void _abrirArea(bool gestor) {
    if (_jaMandou) return;
    _jaMandou = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      abrirCaminho(gestor ? '/admin' : '/clientes');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_aVerificar) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return ListenableBuilder(
      listenable: ClienteEstado.instancia,
      builder: (context, _) {
        final conta = ClienteEstado.instancia.conta;
        if (conta != null) {
          _abrirArea(conta.gestor);
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return const ContaClienteScreen();
      },
    );
  }
}
