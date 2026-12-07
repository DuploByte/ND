import 'package:flutter/material.dart';

import '../data/agenda_local.dart';
import '../data/agenda_remota.dart';
import '../estado/agenda_estado.dart';
import '../estado/cliente_estado.dart';
import '../services/cliente_sessao.dart';
import '../util/navegar.dart' if (dart.library.html) '../util/navegar_web.dart';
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
    if (!AgendaEstado.instancia.pronta) return;
    final repo = AgendaEstado.instancia.repositorio;
    setState(() => _aEnviar = true);
    try {
      final conta = switch (repo) {
        AgendaRemota() when _criar => await repo.criarConta(
            nome: _nome.text,
            telefone: _telefone.text,
            email: _email.text,
            senha: _senha.text,
          ),
        AgendaRemota() => await repo.entrar(email: _email.text, senha: _senha.text),
        AgendaLocal() when _criar => await repo.criarConta(
            nome: _nome.text,
            telefone: _telefone.text,
            email: _email.text,
            senha: _senha.text,
          ),
        AgendaLocal() => await repo.entrarConta(email: _email.text, senha: _senha.text),
        _ => null,
      };
      if (conta == null || !mounted) return;
      if (repo is AgendaLocal) await ClienteSessao.guardar(conta.token);
      ClienteEstado.instancia.definir(conta);
      abrirCaminho(conta.gestor ? '/admin' : '/clientes');
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    } finally {
      if (mounted) setState(() => _aEnviar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              children: [
                const MarcaNd(),
                const SizedBox(height: 28),
                if (_criar) ...[
                  TextField(
                    controller: _nome,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _telefone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Telefone'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _senha,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  decoration: const InputDecoration(labelText: 'Palavra-passe'),
                  onSubmitted: (_) => _aEnviar ? null : _submeter(),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _aEnviar ? null : _submeter,
                  child: Text(_criar ? 'Criar conta' : 'Entrar'),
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
      ),
    );
  }
}
