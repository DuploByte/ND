import 'package:flutter/material.dart';

import '../data/agenda_remota.dart';
import '../data/resumo_cliente.dart';
import '../estado/agenda_estado.dart';
import '../estado/cliente_estado.dart';
import '../util/navegar.dart' if (dart.library.html) '../util/navegar_web.dart';
import '../widgets/barra.dart';
import '../widgets/comando_menu.dart';
import '../widgets/largura.dart';
import 'gestao/definicoes_gestao_screen.dart';
import 'servico_screen.dart';

class DestinoCliente extends InheritedWidget {
  const DestinoCliente({super.key, required this.irParaPainel, required super.child});

  final VoidCallback irParaPainel;

  static DestinoCliente? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DestinoCliente>();
  }

  @override
  bool updateShouldNotify(DestinoCliente oldWidget) => irParaPainel != oldWidget.irParaPainel;
}

class _Secao {
  const _Secao({required this.titulo, required this.icone, required this.ecra});

  final String titulo;
  final IconData icone;
  final Widget ecra;
}

class AreaCliente extends StatefulWidget {
  const AreaCliente({super.key, required this.nome, required this.pagina});

  final String nome;
  final Widget pagina;

  @override
  State<AreaCliente> createState() => _AreaClienteState();
}

class _AreaClienteState extends State<AreaCliente> {
  final _andaime = GlobalKey<ScaffoldState>();
  final _navegador = GlobalKey<NavigatorState>();
  var _indice = 0;
  late final List<_Secao> _secoes = [
    _Secao(titulo: 'Painel', icone: Icons.dashboard_outlined, ecra: PainelCliente(nome: widget.nome)),
    _Secao(titulo: 'Local da empresa', icone: Icons.place_outlined, ecra: widget.pagina),
    const _Secao(titulo: 'Marcações', icone: Icons.event_available_outlined, ecra: ServicoScreen()),
    const _Secao(
      titulo: 'Aparência',
      icone: Icons.palette_outlined,
      ecra: DefinicoesGestaoScreen(soAparencia: true),
    ),
  ];

  void _escolher(int indice) {
    setState(() => _indice = indice);
    _navegador.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => _secoes[indice].ecra),
      (route) => false,
    );
    _andaime.currentState?.closeDrawer();
  }

  Future<void> _sair() async {
    await ClienteEstado.instancia.sair();
    abrirCaminho('/');
  }

  @override
  Widget build(BuildContext context) {
    return DestinoCliente(
      irParaPainel: () => _escolher(0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final largo = constraints.maxWidth >= 960;
          return ComandoMenu(
            abrir: largo ? null : () => _andaime.currentState?.openDrawer(),
            child: Scaffold(
              key: _andaime,
              drawer: largo ? null : Drawer(child: _menu(context)),
              body: Row(
                children: [
                  if (largo)
                    SizedBox(
                      width: 268,
                      child: Material(
                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                        child: _menu(context),
                      ),
                    ),
                  Expanded(
                    child: Navigator(
                      key: _navegador,
                      initialRoute: '/',
                      onGenerateRoute: (settings) {
                        return MaterialPageRoute<void>(
                          settings: settings,
                          builder: (_) => _secoes[_indice].ecra,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    final claro = Theme.of(context).brightness == Brightness.light;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              children: [
                Image.asset(
                  claro ? 'assets/logo_preto.png' : 'assets/logo_branco.png',
                  height: 200,
                  filterQuality: FilterQuality.high,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 12),
                Text(
                  'Nature Derme',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  'cliente',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cor.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (var i = 0; i < _secoes.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _ItemMenu(
                      titulo: _secoes[i].titulo,
                      icone: _secoes[i].icone,
                      selecionado: i == _indice,
                      onTap: () => _escolher(i),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: _ItemMenu(
              titulo: 'Sair',
              icone: Icons.logout,
              selecionado: false,
              onTap: _sair,
            ),
          ),
        ],
      ),
    );
  }
}

class PainelCliente extends StatefulWidget {
  const PainelCliente({super.key, required this.nome});

  final String nome;

  @override
  State<PainelCliente> createState() => _PainelClienteState();
}

class _PainelClienteState extends State<PainelCliente> {
  ResumoCliente _resumo = const ResumoCliente();
  bool _aCarregar = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final repo = AgendaEstado.instancia.repositorioOrNull;
    if (repo is! AgendaRemota) {
      if (mounted) setState(() => _aCarregar = false);
      return;
    }
    try {
      final marcacoes = await repo.listarMinhasMarcacoes();
      if (!mounted) return;
      setState(() {
        _resumo = resumirMarcacoes(marcacoes, DateTime.now());
        _aCarregar = false;
        _erro = null;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _aCarregar = false;
        _erro = erro.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final podeMarcar = AgendaEstado.instancia.pronta;
    return Scaffold(
      appBar: const Barra(title: Text('Painel')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: podeMarcar
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const ServicoScreen()),
                );
              }
            : null,
        icon: const Icon(Icons.add),
        label: const Text('Efetuar marcação'),
      ),
      body: Largura(
        maxima: 880,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            Text(
              'Olá, ${widget.nome}',
              style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'As tuas marcações',
              style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            if (_aCarregar)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_erro != null)
              Text(_erro!, style: TextStyle(color: tema.colorScheme.error))
            else ...[
              LayoutBuilder(
                builder: (context, constraints) {
                  final colunas = constraints.maxWidth >= 640 ? 3 : 1;
                  const intervalo = 12.0;
                  final largura = (constraints.maxWidth - intervalo * (colunas - 1)) / colunas;
                  return Wrap(
                    spacing: intervalo,
                    runSpacing: intervalo,
                    children: [
                      _Numero(largura: largura, valor: _resumo.agendadas, legenda: 'Agendadas'),
                      _Numero(largura: largura, valor: _resumo.efetuadas, legenda: 'Efetuadas'),
                      _Numero(largura: largura, valor: _resumo.canceladas, legenda: 'Canceladas', suave: true),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Com quem mais faz marcação'),
                  subtitle: Text(
                    _resumo.profissional == null || _resumo.profissional!.isEmpty
                        ? 'Ainda sem marcações'
                        : '${_resumo.profissional} · ${_resumo.vezes}',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({
    required this.largura,
    required this.valor,
    required this.legenda,
    this.suave = false,
  });

  final double largura;
  final int valor;
  final String legenda;
  final bool suave;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = suave ? tema.colorScheme.onSurface.withValues(alpha: 0.55) : tema.colorScheme.onSurface;
    return SizedBox(
      width: largura,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$valor', style: tema.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: cor)),
              const SizedBox(height: 4),
              Text(legenda, style: TextStyle(color: cor)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({
    required this.titulo,
    required this.icone,
    required this.selecionado,
    required this.onTap,
  });

  final String titulo;
  final IconData icone;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Material(
      color: selecionado ? cor.primary.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icone, color: selecionado ? cor.primary : cor.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
                      color: selecionado ? cor.primary : cor.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
