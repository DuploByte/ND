import 'package:flutter/material.dart';

import '../../estado/agenda_estado.dart';
import '../../estado/lembrete_estado.dart';
import '../../estado/tema_estado.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';
import 'gestores_screen.dart';
import 'lembretes_screen.dart';
import 'marcacoes_distancia_screen.dart';

class DefinicoesGestaoScreen extends StatelessWidget {
  const DefinicoesGestaoScreen({super.key, this.soAparencia = false});

  final bool soAparencia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: Barra(title: Text(soAparencia ? 'Aparência' : 'Definições')),
      body: Largura(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            TemaEstado.instancia,
            AgendaEstado.instancia,
            LembreteEstado.instancia,
          ]),
          builder: (context, _) {
            final modo = TemaEstado.instancia.modo;
            final ligadas = AgendaEstado.instancia.servidorLigado;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Aparência', style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      _OpcaoTema(
                        icone: Icons.light_mode_outlined,
                        titulo: 'Claro',
                        selecionado: modo == ThemeMode.light,
                        onTap: () => TemaEstado.instancia.definir(ThemeMode.light),
                      ),
                      _OpcaoTema(
                        icone: Icons.dark_mode_outlined,
                        titulo: 'Escuro',
                        selecionado: modo == ThemeMode.dark,
                        onTap: () => TemaEstado.instancia.definir(ThemeMode.dark),
                      ),
                      _OpcaoTema(
                        icone: Icons.brightness_auto_outlined,
                        titulo: 'Automático',
                        subtitulo: 'Segue o modo do sistema',
                        selecionado: modo == ThemeMode.system,
                        onTap: () => TemaEstado.instancia.definir(ThemeMode.system),
                      ),
                    ],
                  ),
                ),
                if (!soAparencia) ...[
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.admin_panel_settings_outlined),
                    title: const Text('Emails da gestão'),
                    subtitle: const Text('Quem entra na gestão'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GestoresScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Lembretes automáticos'),
                    subtitle: Text(LembreteEstado.instancia.aviso),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LembretesScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.public),
                    title: const Text('Site e domínio'),
                    subtitle: Text(
                      ligadas ? 'Site online' : 'Ver como o site está publicado',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MarcacoesDistanciaScreen()),
                      );
                    },
                  ),
                ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OpcaoTema extends StatelessWidget {
  const _OpcaoTema({
    required this.icone,
    required this.titulo,
    required this.selecionado,
    required this.onTap,
    this.subtitulo,
  });

  final IconData icone;
  final String titulo;
  final String? subtitulo;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icone, color: selecionado ? cor.primary : null),
      title: Text(titulo),
      subtitle: subtitulo == null ? null : Text(subtitulo!),
      trailing: selecionado ? Icon(Icons.check, color: cor.primary) : null,
      onTap: onTap,
    );
  }
}
