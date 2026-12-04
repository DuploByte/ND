import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../estado/agenda_estado.dart';
import '../widgets/marca_nd.dart';

class MotorScreen extends StatelessWidget {
  const MotorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: ListenableBuilder(
        listenable: AgendaEstado.instancia,
        builder: (context, _) {
          final estado = AgendaEstado.instancia;
          final publico = estado.enderecoPublico;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(32),
                children: [
                  const MarcaNd(compacto: true),
                  const SizedBox(height: 28),
                  const _ContaGestaoInicial(),
                  const SizedBox(height: 28),
                  Text(
                    'Teste local do site',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A Nature Derme é um site. Este ecrã só serve para testar neste PC. '
                    'Para ficar sempre online com domínio teu, corre o servidor no VPS (ver README).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: tema.colorScheme.onSurfaceVariant, height: 1.4),
                  ),
                  if (estado.erroInicial != null) ...[
                    const SizedBox(height: 16),
                    Text(estado.erroInicial!, style: TextStyle(color: tema.colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  const _Endereco(titulo: 'Neste computador', url: 'http://127.0.0.1:8080'),
                  if (estado.servidorLigado && publico != null && publico.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Endereco(titulo: 'Na internet', url: publico),
                  ] else if (estado.erroServidor != null) ...[
                    const SizedBox(height: 12),
                    Text(estado.erroServidor!, style: TextStyle(color: tema.colorScheme.error)),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Gestão em /admin. Clientes em /clientes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ContaGestaoInicial extends StatefulWidget {
  const _ContaGestaoInicial();

  @override
  State<_ContaGestaoInicial> createState() => _ContaGestaoInicialState();
}

class _ContaGestaoInicialState extends State<_ContaGestaoInicial> {
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _aVerificar = true;
  bool _existe = false;
  bool _aGuardar = false;

  @override
  void initState() {
    super.initState();
    _ler();
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _ler() async {
    final local = AgendaEstado.instancia.local;
    if (local == null) {
      if (mounted) setState(() => _aVerificar = false);
      return;
    }
    final existe = await local.existeGestor();
    if (mounted) {
      setState(() {
        _existe = existe;
        _aVerificar = false;
      });
    }
  }

  Future<void> _criar() async {
    final local = AgendaEstado.instancia.local;
    if (local == null) return;
    setState(() => _aGuardar = true);
    try {
      await local.criarConta(
        nome: _nome.text,
        telefone: _telefone.text,
        email: _email.text,
        senha: _senha.text,
        gestor: true,
      );
      if (!mounted) return;
      setState(() => _existe = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conta de gestão criada. Entra no site com este email.')),
      );
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    } finally {
      if (mounted) setState(() => _aGuardar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_aVerificar || _existe || AgendaEstado.instancia.local == null) {
      return const SizedBox.shrink();
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Conta de gestão', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Cria aqui o primeiro email da gestão. No site, esse email abre a gestão. Os outros abrem a área de cliente.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nome,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _telefone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefone'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _senha,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Palavra-passe'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _aGuardar ? null : _criar,
              child: const Text('Criar conta de gestão'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Endereco extends StatelessWidget {
  const _Endereco({required this.titulo, required this.url});

  final String titulo;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SelectableText(url),
            const SizedBox(height: 4),
            SelectableText('$url/admin'),
            SelectableText('$url/clientes'),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Copiar',
                onPressed: () => Clipboard.setData(ClipboardData(text: url)),
                icon: const Icon(Icons.copy),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
