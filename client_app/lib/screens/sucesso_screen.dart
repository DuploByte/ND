import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/marcacao.dart';
import '../screens/area_cliente.dart';
import '../util/historico_browser.dart' if (dart.library.html) '../util/historico_browser_web.dart';
import '../util/tempo.dart';
import '../widgets/marca_nd.dart';

class SucessoScreen extends StatelessWidget {
  const SucessoScreen({super.key, required this.marcacao});

  final Marcacao marcacao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final data = capitalizar(DateFormat("EEEE, d 'de' MMMM", 'pt_PT').format(marcacao.data));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 12),
                const MarcaNd(compacto: true),
                const SizedBox(height: 28),
                Icon(Icons.check_circle, color: tema.colorScheme.primary, size: 56),
                const SizedBox(height: 16),
                Text(
                  'Marcação confirmada',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  '${marcacao.servicoNome} com ${marcacao.staffNome}\n$data às ${marcacao.horaInicioCurta}',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(marcacao.clienteNome, textAlign: TextAlign.center),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () {
                    final destino = DestinoCliente.maybeOf(context);
                    if (destino != null) {
                      destino.irParaPainel();
                      return;
                    }
                    voltarAoInicio(Navigator.of(context));
                  },
                  child: const Text('A minha página'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
