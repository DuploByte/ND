import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/agenda_repository.dart';
import '../../estado/agenda_estado.dart';
import '../../models/servico.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class ServicosGestaoScreen extends StatefulWidget {
  const ServicosGestaoScreen({super.key});

  @override
  State<ServicosGestaoScreen> createState() => _ServicosGestaoScreenState();
}

class _ServicosGestaoScreenState extends State<ServicosGestaoScreen> {
  late Future<List<Servico>> _future;

  AgendaRepository get _agenda => AgendaEstado.instancia.repositorio;

  @override
  void initState() {
    super.initState();
    _future = _agenda.listarServicos();
  }

  void _recarregar() {
    setState(() {
      _future = _agenda.listarServicos();
    });
  }

  void _aviso(Object erro) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
  }

  Future<void> _criar() async {
    final dados = await showDialog<_DadosServico>(
      context: context,
      builder: (_) => const _EditorServico(),
    );
    if (dados == null) return;
    try {
      await _agenda.criarServico(
        nome: dados.nome,
        duracaoMinutos: dados.duracaoMinutos,
        preco: dados.preco,
      );
      _recarregar();
    } catch (erro) {
      _aviso(erro);
    }
  }

  Future<void> _editar(Servico servico) async {
    final dados = await showDialog<_DadosServico>(
      context: context,
      builder: (_) => _EditorServico(inicial: servico),
    );
    if (dados == null) return;
    try {
      await _agenda.atualizarServico(
        Servico(
          id: servico.id,
          nome: dados.nome,
          duracaoMinutos: dados.duracaoMinutos,
          preco: dados.preco,
          ativo: dados.ativo,
        ),
      );
      _recarregar();
    } catch (erro) {
      _aviso(erro);
    }
  }

  Future<void> _remover(Servico servico) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover serviço'),
        content: Text('Remover ${servico.nome}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remover')),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      final aviso = await _agenda.apagarServico(servico.id);
      _recarregar();
      if (aviso != null) _aviso(aviso);
    } catch (erro) {
      _aviso(erro);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(title: const Text('Serviços')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _criar,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: Largura(
        child: FutureBuilder<List<Servico>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString()));
            }
            final lista = snapshot.data ?? [];
            if (lista.isEmpty) {
              return const Center(child: Text('Ainda não há serviços.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: lista.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final servico = lista[index];
                final preco = servico.preco == null ? '' : ' · ${servico.preco!.toStringAsFixed(2)} €';
                final estado = servico.ativo ? '' : ' · inativo';
                return Card(
                  child: ListTile(
                    title: Text(servico.nome),
                    subtitle: Text('${servico.duracaoMinutos} min$preco$estado'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (valor) {
                        if (valor == 'editar') _editar(servico);
                        if (valor == 'remover') _remover(servico);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'editar', child: Text('Editar')),
                        PopupMenuItem(value: 'remover', child: Text('Remover')),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _DadosServico {
  const _DadosServico({
    required this.nome,
    required this.duracaoMinutos,
    this.preco,
    required this.ativo,
  });

  final String nome;
  final int duracaoMinutos;
  final double? preco;
  final bool ativo;
}

class _EditorServico extends StatefulWidget {
  const _EditorServico({this.inicial});

  final Servico? inicial;

  @override
  State<_EditorServico> createState() => _EditorServicoState();
}

class _EditorServicoState extends State<_EditorServico> {
  late final TextEditingController _nome;
  late final TextEditingController _duracao;
  late final TextEditingController _preco;
  late bool _ativo;
  String? _erro;

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    _nome = TextEditingController(text: inicial?.nome ?? '');
    _duracao = TextEditingController(
      text: inicial == null ? '' : '${inicial.duracaoMinutos}',
    );
    _preco = TextEditingController(
      text: inicial?.preco == null ? '' : inicial!.preco!.toStringAsFixed(2),
    );
    _ativo = inicial?.ativo ?? true;
  }

  @override
  void dispose() {
    _nome.dispose();
    _duracao.dispose();
    _preco.dispose();
    super.dispose();
  }

  void _guardar() {
    final nome = _nome.text.trim();
    final duracao = int.tryParse(_duracao.text.trim());
    if (nome.isEmpty || duracao == null) {
      setState(() => _erro = 'Preenche o nome e a duração em minutos.');
      return;
    }
    double? preco;
    final precoTexto = _preco.text.trim().replaceAll('€', '').replaceAll(',', '.');
    if (precoTexto.isNotEmpty) {
      preco = double.tryParse(precoTexto);
      if (preco == null) {
        setState(() => _erro = 'O preço tem de ser um número.');
        return;
      }
    }
    Navigator.pop(
      context,
      _DadosServico(
        nome: nome,
        duracaoMinutos: duracao,
        preco: preco,
        ativo: _ativo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.inicial == null ? 'Novo serviço' : 'Editar serviço'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _duracao,
              decoration: const InputDecoration(labelText: 'Duração (minutos)'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _preco,
              decoration: const InputDecoration(labelText: 'Preço (€)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            if (widget.inicial != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ativo'),
                value: _ativo,
                onChanged: (valor) => setState(() => _ativo = valor),
              ),
            if (_erro != null)
              Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
