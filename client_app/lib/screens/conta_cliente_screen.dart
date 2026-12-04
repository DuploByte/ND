import 'package:flutter/material.dart';

import '../data/agenda_remota.dart';
import '../estado/agenda_estado.dart';
import '../estado/cliente_estado.dart';
import '../widgets/largura.dart';
import '../widgets/marca_nd.dart';

class ContaClienteScreen extends StatefulWidget {
  const ContaClienteScreen({super.key});

  @override
  State<ContaClienteScreen> createState() => _ContaClienteScreenState();
}

class _ContaClienteScreenState extends State<ContaClienteScreen> {
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _criar = false;
  bool _aEnviar = false;

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _submeter() async {
    final repo = AgendaEstado.instancia.repositorio;
    if (repo is! AgendaRemota) return;
    setState(() => _aEnviar = true);
    try {
      final conta = _criar
          ? await repo.criarConta(
              nome: _nome.text,
              telefone: _telefone.text,
              email: _email.text,
              senha: _senha.text,
            )
          : await repo.entrar(email: _email.text, senha: _senha.text);
      ClienteEstado.instancia.definir(conta);
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    } finally {
      if (mounted) setState(() => _aEnviar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Largura(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 12),
              const MarcaNd(compacto: true),
              const SizedBox(height: 28),
              Text(
                _criar ? 'Criar conta' : 'Iniciar sessão',
                textAlign: TextAlign.center,
                style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Se este email estiver associado à gestão, entras na gestão. Caso contrário, entras na área de cliente.',
                textAlign: TextAlign.center,
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              if (_criar) ...[
                TextField(
                  controller: _nome,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _telefone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Telefone'),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _senha,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Palavra-passe'),
                onSubmitted: (_) => _aEnviar ? null : _submeter(),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _aEnviar ? null : _submeter,
                child: Text(_criar ? 'Criar conta' : 'Iniciar sessão'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _aEnviar ? null : () => setState(() => _criar = !_criar),
                child: Text(_criar ? 'Já tenho conta' : 'Criar conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
