import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/agenda_repository.dart';
import '../../estado/agenda_estado.dart';
import '../../models/marcacao.dart';
import '../../util/tempo.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';
import 'nova_marcacao_screen.dart';

class MarcacoesGestaoScreen extends StatefulWidget {
  const MarcacoesGestaoScreen({super.key});

  @override
  State<MarcacoesGestaoScreen> createState() => _MarcacoesGestaoScreenState();
}

class _MarcacoesGestaoScreenState extends State<MarcacoesGestaoScreen> {
  late Future<List<Marcacao>> _future;
  bool _historico = false;

  AgendaRepository get _agenda => AgendaEstado.instancia.repositorio;

  @override
  void initState() {
    super.initState();
    _future = _agenda.listarMarcacoes();
  }

  void _recarregar() {
    setState(() {
      _future = _agenda.listarMarcacoes();
    });
  }

  Future<void> _cancelar(Marcacao marcacao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar marcação'),
        content: const Text('Esta marcação fica cancelada e o horário volta a ficar livre.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar marcação'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await _agenda.cancelarMarcacao(marcacao.id);
      _recarregar();
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    }
  }

  Future<void> _nova() async {
    final criou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NovaMarcacaoScreen()),
    );
    if (criou == true) _recarregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(title: const Text('Marcações')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nova,
        icon: const Icon(Icons.add),
        label: const Text('Nova marcação'),
      ),
      body: Largura(
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Mostrar histórico completo'),
              value: _historico,
              onChanged: (valor) => setState(() => _historico = valor),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<Marcacao>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final hoje = dataIso(soData(DateTime.now()));
                  final lista = (snapshot.data ?? []).where((marcacao) {
                    if (_historico) return true;
                    return dataIso(marcacao.data).compareTo(hoje) >= 0;
                  }).toList();
                  if (lista.isEmpty) {
                    return Center(
                      child: Text(_historico ? 'Ainda não há marcações.' : 'Sem marcações futuras.'),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: lista.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final marcacao = lista[index];
                      final data = DateFormat('dd/MM/yyyy').format(marcacao.data);
                      final lembrete = marcacao.emailLembrete;
                      final contacto = [
                        marcacao.clienteTelefone,
                        marcacao.clienteEmail,
                        if (lembrete != null &&
                            lembrete.toLowerCase() != (marcacao.clienteEmail ?? '').toLowerCase())
                          'Lembrete: $lembrete',
                      ].whereType<String>().join(' · ');
                      return Card(
                        child: ListTile(
                          title: Text(
                            '$data ${marcacao.horaInicioCurta} · ${marcacao.clienteNome}',
                            style: TextStyle(
                              color: marcacao.cancelada
                                  ? Theme.of(context).colorScheme.onSurfaceVariant
                                  : null,
                            ),
                          ),
                          subtitle: Text(
                            '${marcacao.servicoNome} · ${marcacao.staffNome}'
                            '${contacto.isEmpty ? '' : '\n$contacto'}'
                            '${marcacao.cancelada ? '\nCancelada' : ''}'
                            '${marcacao.lembreteEnviado ? '\nLembrete enviado' : ''}',
                          ),
                          isThreeLine: contacto.isNotEmpty || marcacao.cancelada || marcacao.lembreteEnviado,
                          trailing: marcacao.cancelada
                              ? null
                              : TextButton(
                                  onPressed: () => _cancelar(marcacao),
                                  child: const Text('Cancelar'),
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
