import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../local_clinica.dart';
import 'mapa_vista.dart' if (dart.library.html) 'mapa_vista_web.dart';

class MapaClinica extends StatelessWidget {
  const MapaClinica({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const VistaMapa(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final morada = Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        LocalClinica.nome,
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      Text(
                        LocalClinica.morada,
                        style: TextStyle(color: claro ? const Color(0xFF5C534F) : const Color(0xFFC8BEB8)),
                      ),
                    ],
                  ),
                );
                final abrir = TextButton(
                  onPressed: () => launchUrl(LocalClinica.ligacao, mode: LaunchMode.externalApplication),
                  child: const Text('Abrir mapa'),
                );
                if (constraints.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.place, color: tema.colorScheme.primary),
                          const SizedBox(width: 10),
                          morada,
                        ],
                      ),
                      Align(alignment: Alignment.centerRight, child: abrir),
                    ],
                  );
                }
                return Row(
                  children: [
                    Icon(Icons.place, color: tema.colorScheme.primary),
                    const SizedBox(width: 10),
                    morada,
                    abrir,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
