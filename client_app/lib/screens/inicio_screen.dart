import 'package:flutter/material.dart';

import '../configuracao.dart';
import '../estado/agenda_estado.dart';
import '../services/definicoes.dart';
import '../util/papel.dart';
import 'definicoes_screen.dart';
import 'pin_screen.dart';
import 'servico_screen.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (eGestorWindows) return const _EntradaGestor();
    if (eClienteTelefone) return const _EntradaCliente();
    return const _EntradaIndisponivel();
  }
}

class _EntradaGestor extends StatelessWidget {
  const _EntradaGestor();

  @override
  Widget build(BuildContext context) {
    final estado = AgendaEstado.instancia;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Nature Derme')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: tema.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tema.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(Icons.spa, size: 28, color: tema.colorScheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Agenda da clínica',
                      style: tema.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aqui geres profissionais, serviços, horários e marcações.',
                      style: TextStyle(color: tema.colorScheme.onSurfaceVariant, height: 1.4),
                    ),
                    if (estado.erroInicial != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        estado.erroInicial!,
                        style: TextStyle(color: tema.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: estado.erroInicial == null ? () => _abrirGestao(context) : null,
                      child: const Text('Gestão'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _abrirGestao(BuildContext context) async {
    final pin = await Definicoes.pin();
    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PinScreen(criar: pin == null)),
    );
  }
}

class _EntradaCliente extends StatelessWidget {
  const _EntradaCliente();

  @override
  Widget build(BuildContext context) {
    final estado = AgendaEstado.instancia;
    final tema = Theme.of(context);
    final ligada = estado.pronta;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nature Derme'),
        actions: [
          if (enderecoAgenda.trim().isEmpty)
            IconButton(
              tooltip: 'Endereço da agenda',
              onPressed: () => _abrirLigacao(context),
              icon: const Icon(Icons.settings),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.spa, size: 64, color: tema.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'Marca o teu tratamento',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  ligada
                      ? 'Podes marcar de onde estiveres.'
                      : 'Ainda falta o endereço público da agenda.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () {
                    if (!AgendaEstado.instancia.pronta) {
                      _abrirLigacao(context);
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ServicoScreen()),
                    );
                  },
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text(ligada ? 'Marcar consulta' : 'Configurar endereço'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _abrirLigacao(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DefinicoesScreen()),
    );
  }
}

class _EntradaIndisponivel extends StatelessWidget {
  const _EntradaIndisponivel();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'A gestão abre-se no Windows. A marcação abre-se no telemóvel.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
