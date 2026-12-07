import 'package:flutter/material.dart';

import '../../data/agenda_repository.dart';
import '../../estado/agenda_estado.dart';
import '../../models/servico.dart';
import '../../models/staff.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class StaffGestaoScreen extends StatefulWidget {
  const StaffGestaoScreen({super.key});

  @override
  State<StaffGestaoScreen> createState() => _StaffGestaoScreenState();
}

class _StaffGestaoScreenState extends State<StaffGestaoScreen> {
  late Future<List<Staff>> _future;

  AgendaRepository get _agenda => AgendaEstado.instancia.repositorio;

  @override
  void initState() {
    super.initState();
    _future = _agenda.listarStaff();
  }

  void _recarregar() {
    setState(() {
      _future = _agenda.listarStaff();
    });
  }

  void _aviso(Object erro) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
  }

  Future<void> _criar() async {
    final dados = await showDialog<_DadosStaff>(
      context: context,
      builder: (_) => const _EditorStaff(),
    );
    if (dados == null) return;
    try {
      await _agenda.criarStaff(nome: dados.nome, email: dados.email, telefone: dados.telefone);
      _recarregar();
    } catch (erro) {
      _aviso(erro);
    }
  }

  Future<void> _editar(Staff pessoa) async {
    final dados = await showDialog<_DadosStaff>(
      context: context,
      builder: (_) => _EditorStaff(inicial: pessoa),
    );
    if (dados == null) return;
    try {
      await _agenda.atualizarStaff(
        Staff(
          id: pessoa.id,
          nome: dados.nome,
          email: dados.email,
          telefone: dados.telefone,
          ativo: dados.ativo,
        ),
      );
      _recarregar();
    } catch (erro) {
      _aviso(erro);
    }
  }

  Future<void> _servicos(Staff pessoa) async {
    try {
      final servicos = await _agenda.listarServicos();
      final ativos = servicos.where((servico) => servico.ativo).toList();
      if (!mounted) return;
      if (ativos.isEmpty) {
        _aviso('Adiciona um serviço antes de o associar a um profissional.');
        return;
      }
      final atuais = (await _agenda.servicosDoStaff(pessoa.id)).toSet();
      if (!mounted) return;
      final escolhidos = await showDialog<Set<int>>(
        context: context,
        builder: (_) => _ServicosStaff(servicos: ativos, selecionados: atuais),
      );
      if (escolhidos == null) return;
      await _agenda.definirServicosDoStaff(pessoa.id, escolhidos.toList());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Serviços atualizados.')),
      );
    } catch (erro) {
      _aviso(erro);
    }
  }

  Future<void> _remover(Staff pessoa) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover profissional'),
        content: Text('Remover ${pessoa.nome}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remover')),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      final aviso = await _agenda.apagarStaff(pessoa.id);
      _recarregar();
      if (aviso != null) _aviso(aviso);
    } catch (erro) {
      _aviso(erro);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Barra(title: const Text('Profissionais')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _criar,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: Largura(
        child: FutureBuilder<List<Staff>>(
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
              return const Center(child: Text('Ainda não há profissionais.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: lista.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final pessoa = lista[index];
                final detalhes = [
                  if (pessoa.telefone != null) pessoa.telefone!,
                  if (pessoa.email != null) pessoa.email!,
                ].join(' · ');
                return Card(
                  child: ListTile(
                    title: Text(pessoa.ativo ? pessoa.nome : '${pessoa.nome} (inativo)'),
                    subtitle: detalhes.isEmpty ? null : Text(detalhes),
                    trailing: PopupMenuButton<String>(
                      onSelected: (valor) {
                        switch (valor) {
                          case 'servicos':
                            _servicos(pessoa);
                          case 'editar':
                            _editar(pessoa);
                          case 'remover':
                            _remover(pessoa);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'servicos', child: Text('Serviços')),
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

class _DadosStaff {
  const _DadosStaff({
    required this.nome,
    this.email,
    this.telefone,
    required this.ativo,
  });

  final String nome;
  final String? email;
  final String? telefone;
  final bool ativo;
}

class _EditorStaff extends StatefulWidget {
  const _EditorStaff({this.inicial});

  final Staff? inicial;

  @override
  State<_EditorStaff> createState() => _EditorStaffState();
}

class _EditorStaffState extends State<_EditorStaff> {
  late final TextEditingController _nome;
  late final TextEditingController _email;
  late final TextEditingController _telefone;
  late bool _ativo;
  String? _erro;

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    _nome = TextEditingController(text: inicial?.nome ?? '');
    _email = TextEditingController(text: inicial?.email ?? '');
    _telefone = TextEditingController(text: inicial?.telefone ?? '');
    _ativo = inicial?.ativo ?? true;
  }

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _telefone.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_nome.text.trim().isEmpty) {
      setState(() => _erro = 'Preenche o nome.');
      return;
    }
    Navigator.pop(
      context,
      _DadosStaff(
        nome: _nome.text.trim(),
        email: _email.text.trim(),
        telefone: _telefone.text.trim(),
        ativo: _ativo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.inicial == null ? 'Novo profissional' : 'Editar profissional'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _telefone,
              decoration: const InputDecoration(labelText: 'Telefone'),
              keyboardType: TextInputType.phone,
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

class _ServicosStaff extends StatefulWidget {
  const _ServicosStaff({required this.servicos, required this.selecionados});

  final List<Servico> servicos;
  final Set<int> selecionados;

  @override
  State<_ServicosStaff> createState() => _ServicosStaffState();
}

class _ServicosStaffState extends State<_ServicosStaff> {
  late final Set<int> _escolhidos = {...widget.selecionados};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Serviços deste profissional'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final servico in widget.servicos)
              CheckboxListTile(
                value: _escolhidos.contains(servico.id),
                title: Text(servico.nome),
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (valor) {
                  setState(() {
                    if (valor == true) {
                      _escolhidos.add(servico.id);
                    } else {
                      _escolhidos.remove(servico.id);
                    }
                  });
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _escolhidos),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
