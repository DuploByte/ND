import 'package:flutter/material.dart';

import 'conta_cliente_screen.dart';

/// Página inicial: logo, nome, email e palavra-passe.
/// Abrir a aplicação ou a raiz do site fica sempre aqui.
class EntradaSite extends StatelessWidget {
  const EntradaSite({super.key});

  @override
  Widget build(BuildContext context) {
    return const ContaClienteScreen();
  }
}
