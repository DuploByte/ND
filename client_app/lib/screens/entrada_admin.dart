import 'package:flutter/material.dart';

import '../estado/cliente_estado.dart';
import '../util/navegar.dart' if (dart.library.html) '../util/navegar_web.dart';
import 'conta_cliente_screen.dart';
import 'gestao/gestao_screen.dart';

class EntradaAdmin extends StatefulWidget {
  const EntradaAdmin({super.key});

  @override
  State<EntradaAdmin> createState() => _EntradaAdminState();
}

class _EntradaAdminState extends State<EntradaAdmin> {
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

  @override
  Widget build(BuildContext context) {
    if (_aVerificar) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return ListenableBuilder(
      listenable: ClienteEstado.instancia,
      builder: (context, _) {
        final conta = ClienteEstado.instancia.conta;
        if (conta == null) return const ContaClienteScreen();
        if (!conta.gestor) {
          if (!_jaMandou) {
            _jaMandou = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => abrirCaminho('/clientes'));
          }
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return const GestaoScreen();
      },
    );
  }
}
