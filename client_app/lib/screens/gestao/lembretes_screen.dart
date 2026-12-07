import 'package:flutter/material.dart';

import '../../data/agenda_remota.dart';
import '../../estado/agenda_estado.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class LembretesScreen extends StatefulWidget {
  const LembretesScreen({super.key});

  @override
  State<LembretesScreen> createState() => _LembretesScreenState();
}

class _LembretesScreenState extends State<LembretesScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _host = TextEditingController();
  bool _ativos = true;
  int _horas = 24;
  String _servico = 'gmail';
  int _porta = 587;
  bool _aCarregar = true;
  bool _aGuardar = false;
  bool _temSenha = false;

  @override
  void initState() {
    super.initState();
    _ler();
  }

  Future<void> _ler() async {
    try {
      final dados = await _remoto().lerLembretes();
      if (!mounted) return;
      setState(() {
        _ativos = dados['ativos'] == true;
        _horas = dados['horas'] is int ? dados['horas'] as int : 24;
        _servico = dados['servico'] as String? ?? 'gmail';
        _porta = dados['porta'] is int ? dados['porta'] as int : 587;
        _email.text = dados['email'] as String? ?? '';
        _host.text = dados['host'] as String? ?? '';
        _temSenha = dados['tem_senha'] == true;
        _aCarregar = false;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() => _aCarregar = false);
      _aviso(erro.toString());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    _host.dispose();
    super.dispose();
  }

  AgendaRemota _remoto() {
    final repo = AgendaEstado.instancia.repositorio;
    if (repo is AgendaRemota) return repo;
    throw StateError('Abre a gestão no site, em /admin.');
  }

  Future<bool> _guardar() async {
    final email = _email.text.trim();
    final host = _host.text.trim();
    if (_ativos) {
      if (email.isEmpty || (!_temSenha && _senha.text.isEmpty)) {
        _aviso('Preenche o email da clínica e a palavra-passe.');
        return false;
      }
      if (_servico == 'outro' && host.isEmpty) {
        _aviso('Indica o servidor de email.');
        return false;
      }
    }
    await _remoto().guardarLembretes({
      'ativos': _ativos,
      'horas': _horas,
      'email': email,
      'senha': _senha.text,
      'servico': _servico,
      'host': host,
      'porta': _porta,
    });
    if (_senha.text.isNotEmpty) _temSenha = true;
    _senha.clear();
    return true;
  }

  Future<void> _guardarEFechar() async {
    setState(() => _aGuardar = true);
    try {
      final guardou = await _guardar();
      if (!guardou || !mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  Future<void> _testar() async {
    setState(() => _aGuardar = true);
    try {
      final guardou = await _guardar();
      if (!guardou) return;
      await _remoto().testarLembretes();
      _aviso('O email de teste saiu para ${_email.text.trim()}.');
    } catch (erro) {
      _aviso(erro.toString());
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: Barra(title: const Text('Lembretes automáticos')),
      body: _aCarregar
          ? const Center(child: CircularProgressIndicator())
          : Largura(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'O computador envia um email à cliente sozinho, antes da hora. Tem de ficar ligado.\n\n'
                    'O WhatsApp não deixa enviar sozinho sem um serviço pago.',
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enviar automaticamente'),
                    value: _ativos,
                    onChanged: (valor) => setState(() => _ativos = valor),
                  ),
                  const SizedBox(height: 8),
                  Text('Quando', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        for (final horas in [24, 12, 2])
                          ListTile(
                            title: Text(horas == 2 ? '2 horas antes' : '$horas horas antes'),
                            trailing: _horas == horas ? Icon(Icons.check, color: tema.colorScheme.primary) : null,
                            onTap: () => setState(() => _horas = horas),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Email da clínica', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _servico,
                    decoration: const InputDecoration(labelText: 'Serviço'),
                    items: const [
                      DropdownMenuItem(value: 'gmail', child: Text('Gmail')),
                      DropdownMenuItem(value: 'outlook', child: Text('Outlook')),
                      DropdownMenuItem(value: 'outro', child: Text('Outro')),
                    ],
                    onChanged: (valor) {
                      if (valor == null) return;
                      setState(() => _servico = valor);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _senha,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Palavra-passe',
                      hintText: _temSenha ? 'Já está guardada. Escreve só se quiseres mudar.' : null,
                    ),
                  ),
                  if (_servico == 'gmail') ...[
                    const SizedBox(height: 8),
                    Text(
                      'No Gmail, a palavra-passe normal não chega. Cria uma palavra-passe de aplicação na conta Google e cola-a aqui.',
                      style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                    ),
                  ],
                  if (_servico == 'outro') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _host,
                      decoration: const InputDecoration(
                        labelText: 'Servidor',
                        hintText: 'smtp.exemplo.com',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue: _porta == 465 ? 465 : 587,
                      decoration: const InputDecoration(labelText: 'Porta'),
                      items: const [
                        DropdownMenuItem(value: 587, child: Text('587')),
                        DropdownMenuItem(value: 465, child: Text('465')),
                      ],
                      onChanged: (valor) {
                        if (valor == null) return;
                        setState(() => _porta = valor);
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _aGuardar ? null : _guardarEFechar,
                    child: const Text('Guardar'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _aGuardar ? null : _testar,
                    child: const Text('Enviar email de teste'),
                  ),
                ],
              ),
            ),
    );
  }
}
