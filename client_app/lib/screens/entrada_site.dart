import 'package:flutter/material.dart';

import '../util/navegar.dart' if (dart.library.html) '../util/navegar_web.dart';
import '../widgets/marca_nd.dart';

class EntradaSite extends StatelessWidget {
  const EntradaSite({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MarcaNd(),
                const SizedBox(height: 28),
                Text(
                  'Nature Derme',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Efetua a tua Marcação!!!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => abrirCaminho('/clientes'),
                  child: const Text('Iniciar sessão'),
                ),
                /*const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => abrirCaminho('/admin'),
                  child: const Text('Gestão'),
                ),*/
              ],
            ),
          ),
        ),
      ),
    );
  }
}
