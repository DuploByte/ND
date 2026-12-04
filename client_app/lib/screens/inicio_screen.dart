import 'package:flutter/material.dart';

import '../data/agenda_remota.dart';
import '../data/resumo_cliente.dart';
import '../estado/agenda_estado.dart';
import '../estado/cliente_estado.dart';
import '../util/navegar.dart' if (dart.library.html) '../util/navegar_web.dart';
import '../util/observador_rotas.dart';
import '../widgets/barra.dart';
import '../widgets/largura.dart';
import '../widgets/mapa_clinica.dart';
import '../widgets/marca_nd.dart';
import 'conta_cliente_screen.dart';
import 'servico_screen.dart';

class EntradaCliente extends StatefulWidget {
  const EntradaCliente({super.key});

  @override
  State<EntradaCliente> createState() => _EntradaClienteState();
}

class _EntradaClienteState extends State<EntradaCliente> {
  bool _aVerificar = true;
  bool _jaMandou = false;

  @override
  void initState() {
    super.initState();
    _restaurar();
  }

  Future<void> _restaurar() async {
    await ClienteEstado.instancia.restaurar();
    if (mounted) setState(() => _aVerificar = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_aVerificar) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return ListenableBuilder(
      listenable: ClienteEstado.instancia,
      builder: (context, _) {
        final conta = ClienteEstado.instancia.conta;
        if (conta == null) return const ContaClienteScreen();
        if (conta.gestor) {
          if (!_jaMandou) {
            _jaMandou = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => abrirCaminho('/admin'));
          }
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return _InicioCliente(nome: conta.nome);
      },
    );
  }
}

class _InicioCliente extends StatefulWidget {
  const _InicioCliente({required this.nome});

  final String nome;

  @override
  State<_InicioCliente> createState() => _InicioClienteState();
}

class _InicioClienteState extends State<_InicioCliente> with RouteAware {
  ResumoCliente _resumo = const ResumoCliente();
  List<String> _profissionais = [];
  bool _aCarregar = true;
  String? _erro;
  ModalRoute<void>? _rota;
  int _pedido = 0;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rota = ModalRoute.of(context);
    if (rota == _rota) return;
    if (_rota is PageRoute<void>) observadorRotas.unsubscribe(this);
    _rota = rota;
    if (rota is PageRoute<void>) observadorRotas.subscribe(this, rota);
  }

  @override
  void dispose() {
    if (_rota is PageRoute<void>) observadorRotas.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _carregar();
  }

  Future<void> _carregar() async {
    final pedido = ++_pedido;
    final repo = AgendaEstado.instancia.repositorio;
    if (repo is! AgendaRemota) {
      if (mounted) setState(() => _aCarregar = false);
      return;
    }
    try {
      final marcacoes = await repo.listarMinhasMarcacoes();
      final pessoas = await repo.listarProfissionais();
      if (!mounted || pedido != _pedido) return;
      setState(() {
        _resumo = resumirMarcacoes(marcacoes, DateTime.now());
        _profissionais = pessoas.map((pessoa) => pessoa.nome).toList();
        _aCarregar = false;
        _erro = null;
      });
    } catch (erro) {
      if (!mounted || pedido != _pedido) return;
      setState(() {
        _aCarregar = false;
        _erro = erro.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nomeProfissional = _resumo.profissional ?? textoProfissionais(_profissionais);
    final detalheProfissional = _resumo.vezes > 0
        ? '${_resumo.vezes} ${_resumo.vezes == 1 ? 'marcação' : 'marcações'}'
        : _profissionais.isEmpty
            ? 'Ainda sem profissionais'
            : 'Ainda sem marcações';

    return Scaffold(
      appBar: Barra(
        title: const Text('Nature Derme'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: ClienteEstado.instancia.sair,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Largura(
        maxima: 880,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const MarcaNd(compacto: true),
            const SizedBox(height: 18),
            Text(
              'Olá, ${widget.nome}',
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: AgendaEstado.instancia.pronta
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ServicoScreen()),
                      );
                    }
                  : null,
              child: const Text('Efetuar marcação'),
            ),
            const SizedBox(height: 22),
            const MapaClinica(),
            const SizedBox(height: 14),
            if (_erro != null)
              Text(_erro!, textAlign: TextAlign.center, style: TextStyle(color: tema.colorScheme.error))
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final ladoALado = constraints.maxWidth >= 640;
                  final quem = _Cartao(
                    titulo: 'Com quem mais faz marcação',
                    icone: Icons.person_outline,
                    carregando: _aCarregar,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nomeProfissional.isEmpty ? 'Ainda sem marcações' : nomeProfissional,
                          style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(detalheProfissional),
                      ],
                    ),
                  );
                  final contas = _Cartao(
                    titulo: 'As tuas marcações',
                    icone: Icons.event_available_outlined,
                    carregando: _aCarregar,
                    child: Row(
                      children: [
                        _Conta(valor: _resumo.agendadas, legenda: 'Agendadas'),
                        _Conta(valor: _resumo.efetuadas, legenda: 'Efetuadas'),
                        _Conta(valor: _resumo.canceladas, legenda: 'Canceladas', suave: true),
                      ],
                    ),
                  );
                  if (!ladoALado) {
                    return Column(
                      children: [
                        quem,
                        const SizedBox(height: 14),
                        contas,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: quem),
                      const SizedBox(width: 14),
                      Expanded(child: contas),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({
    required this.titulo,
    required this.icone,
    required this.child,
    required this.carregando,
  });

  final String titulo;
  final IconData icone;
  final Widget child;
  final bool carregando;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 18, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      color: tema.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (carregando)
              const SizedBox(height: 48, child: Center(child: CircularProgressIndicator()))
            else
              child,
          ],
        ),
      ),
    );
  }
}

class _Conta extends StatelessWidget {
  const _Conta({required this.valor, required this.legenda, this.suave = false});

  final int valor;
  final String legenda;
  final bool suave;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = suave ? tema.colorScheme.onSurface.withValues(alpha: 0.55) : tema.colorScheme.onSurface;
    return Expanded(
      child: Column(
        children: [
          Text(
            '$valor',
            style: tema.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: cor),
          ),
          const SizedBox(height: 4),
          Text(legenda, textAlign: TextAlign.center, style: TextStyle(color: cor, fontSize: 13)),
        ],
      ),
    );
  }
}
