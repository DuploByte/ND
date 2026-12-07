import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../estado/agenda_estado.dart';
import '../../models/marcacao.dart';
import '../../util/tempo.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class PainelGestao extends StatefulWidget {
  const PainelGestao({super.key});

  @override
  State<PainelGestao> createState() => _PainelGestaoState();
}

class _PainelGestaoState extends State<PainelGestao> {
  late Future<_ResumoPainel> _resumo;

  @override
  void initState() {
    super.initState();
    _resumo = _carregar();
  }

  Future<_ResumoPainel> _carregar() async {
    if (!AgendaEstado.instancia.pronta) {
      throw StateError('A agenda ainda não está pronta.');
    }
    final repo = AgendaEstado.instancia.repositorio;
    final marcacoes = await repo.listarMarcacoes();
    final staff = await repo.listarStaff();
    final servicos = await repo.listarServicos();
    final hoje = dataIso(soData(DateTime.now()));
    final futuras = marcacoes.where((marcacao) {
      return !marcacao.cancelada && dataIso(marcacao.data).compareTo(hoje) >= 0;
    }).toList()
      ..sort((a, b) {
        final porData = dataIso(a.data).compareTo(dataIso(b.data));
        if (porData != 0) return porData;
        return a.horaInicio.compareTo(b.horaInicio);
      });
    return _ResumoPainel(
      hoje: futuras.where((marcacao) => dataIso(marcacao.data) == hoje).toList(),
      proximas: futuras.take(5).toList(),
      profissionais: staff.where((pessoa) => pessoa.ativo).length,
      servicos: servicos.where((servico) => servico.ativo).length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Barra(title: Text('Painel')),
      body: Largura(
        maxima: 980,
        child: FutureBuilder<_ResumoPainel>(
          future: _resumo,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(child: Text('Não foi possível carregar o painel.'));
            }
            final resumo = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Visão de hoje',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final colunas = constraints.maxWidth >= 760
                        ? 4
                        : constraints.maxWidth >= 420
                            ? 2
                            : 1;
                    const intervalo = 12.0;
                    final largura = (constraints.maxWidth - intervalo * (colunas - 1)) / colunas;
                    return Wrap(
                      spacing: intervalo,
                      runSpacing: intervalo,
                      children: [
                        _Cartao(
                          largura: largura,
                          icone: Icons.today_outlined,
                          valor: '${resumo.hoje.length}',
                          legenda: 'Marcações hoje',
                        ),
                        _Cartao(
                          largura: largura,
                          icone: Icons.event_note_outlined,
                          valor: '${resumo.proximas.length}',
                          legenda: 'Próximas',
                        ),
                        _Cartao(
                          largura: largura,
                          icone: Icons.person_outline,
                          valor: '${resumo.profissionais}',
                          legenda: 'Profissionais',
                        ),
                        _Cartao(
                          largura: largura,
                          icone: Icons.spa_outlined,
                          valor: '${resumo.servicos}',
                          legenda: 'Serviços',
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
                Text(
                  'Agenda de hoje',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (resumo.hoje.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Ainda não há marcações para hoje.'),
                    ),
                  )
                else
                  for (final marcacao in resumo.hoje) _Linha(marcacao: marcacao, comData: false),
                const SizedBox(height: 18),
                Text(
                  'A seguir',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (resumo.proximas.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Não há marcações futuras.'),
                    ),
                  )
                else
                  for (final marcacao in resumo.proximas) _Linha(marcacao: marcacao, comData: true),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ResumoPainel {
  const _ResumoPainel({
    required this.hoje,
    required this.proximas,
    required this.profissionais,
    required this.servicos,
  });

  final List<Marcacao> hoje;
  final List<Marcacao> proximas;
  final int profissionais;
  final int servicos;
}

class _Cartao extends StatelessWidget {
  const _Cartao({
    required this.largura,
    required this.icone,
    required this.valor,
    required this.legenda,
  });

  final double largura;
  final IconData icone;
  final String valor;
  final String legenda;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return SizedBox(
      width: largura,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: cor.primary),
              const SizedBox(height: 12),
              Text(valor, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(legenda),
            ],
          ),
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.marcacao, required this.comData});

  final Marcacao marcacao;
  final bool comData;

  @override
  Widget build(BuildContext context) {
    final data = DateFormat("EEE d MMM", 'pt_PT').format(marcacao.data);
    final quando = comData ? '$data · ${marcacao.horaInicioCurta}' : marcacao.horaInicioCurta;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.schedule),
        title: Text('$quando · ${marcacao.clienteNome}'),
        subtitle: Text('${marcacao.servicoNome} · ${marcacao.staffNome}'),
      ),
    );
  }
}
