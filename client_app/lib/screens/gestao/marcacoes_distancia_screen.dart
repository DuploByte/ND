import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/agenda_remota.dart';
import '../../estado/agenda_estado.dart';
import '../../services/definicoes.dart';
import '../../util/url_agenda.dart';
import '../../widgets/barra.dart';
import '../../widgets/largura.dart';

class MarcacoesDistanciaScreen extends StatefulWidget {
  const MarcacoesDistanciaScreen({super.key});

  @override
  State<MarcacoesDistanciaScreen> createState() => _MarcacoesDistanciaScreenState();
}

class _MarcacoesDistanciaScreenState extends State<MarcacoesDistanciaScreen> {
  final _token = TextEditingController();
  final _endereco = TextEditingController();
  bool _aMudar = false;
  bool _modoServidor = false;

  @override
  void initState() {
    super.initState();
    _lerPublicacao();
  }

  Future<void> _lerPublicacao() async {
    final repo = AgendaEstado.instancia.repositorio;
    if (repo is AgendaRemota) {
      final dados = await repo.lerInternet();
      if (!mounted) return;
      final url = dados['url'] as String? ?? '';
      _endereco.text = url;
      _token.text = dados['token'] as String? ?? '';
      _modoServidor = dados['modo'] == 'servidor';
      AgendaEstado.instancia.aplicarInternet(
        ligado: dados['ligado'] == true,
        url: url.isEmpty ? null : url,
        erro: dados['erro'] as String?,
      );
      setState(() {});
      return;
    }
    final url = await Definicoes.url();
    final token = await Definicoes.tokenNgrok();
    if (!mounted) return;
    _endereco.text = url ?? '';
    _token.text = token ?? '';
  }

  @override
  void dispose() {
    _token.dispose();
    _endereco.dispose();
    super.dispose();
  }

  void _aviso(Object erro) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
  }

  Future<void> _alternarServidor(bool ligar) async {
    setState(() => _aMudar = true);
    try {
      final url = normalizarUrlPublico(_endereco.text);
      if (ligar && (url == null || _token.text.trim().isEmpty)) {
        _aviso('Preenche o token e o endereço público.');
        return;
      }
      if (url != null) _endereco.text = url;
      final repo = AgendaEstado.instancia.repositorio;
      if (repo is AgendaRemota) {
        final dados = await repo.definirInternet(
          token: _token.text.trim(),
          url: url ?? _endereco.text.trim(),
          ligar: ligar,
        );
        final erro = dados['erro'] as String?;
        AgendaEstado.instancia.aplicarInternet(
          ligado: dados['ligado'] == true,
          url: dados['url'] as String?,
          erro: erro,
        );
        if (erro != null && erro.isNotEmpty) _aviso(erro);
        return;
      }
      if (ligar) {
        await Definicoes.guardarTokenNgrok(_token.text);
        await Definicoes.guardarUrl(url);
        final erro = await AgendaEstado.instancia.ligarServidor();
        if (erro != null) _aviso(erro);
      } else {
        await AgendaEstado.instancia.pararServidor();
      }
    } catch (erro) {
      _aviso(erro);
    } finally {
      if (mounted) setState(() => _aMudar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: Barra(title: const Text('Site e domínio')),
      body: Largura(
        child: ListenableBuilder(
          listenable: AgendaEstado.instancia,
          builder: (context, _) {
            final estado = AgendaEstado.instancia;
            if (_modoServidor) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'O site corre no servidor. O computador da clínica pode ficar desligado.',
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Os clientes abrem /clientes e a gestão abre /admin no teu domínio. '
                    'Já não precisas de ngrok nem de deixar o PC ligado.',
                  ),
                  if (estado.enderecoPublico != null && estado.enderecoPublico!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Endereço do site:'),
                    SelectableText(estado.enderecoPublico!),
                  ],
                ],
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Modo antigo: o site neste computador com ngrok.\n\n'
                  'Para o site ficar sempre online com domínio teu, usa o servidor no VPS '
                  '(ver README). Este ecrã só serve se ainda estiveres a testar no PC.\n\n'
                  '1. Cria uma conta grátis em ngrok.com\n'
                  '2. Copia o authtoken e o domínio grátis (acaba em ngrok-free.dev)\n'
                  '3. Cola-os aqui e liga a opção\n\n'
                  'Ignora o passo 4 do ngrok. O policy.yaml com login Google impede os clientes de entrar.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _token,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Token do ngrok'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _endereco,
                  decoration: const InputDecoration(
                    labelText: 'Endereço público',
                    hintText: 'o-teu-nome.ngrok-free.dev',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aceitar marcações na internet'),
                  value: estado.servidorLigado,
                  onChanged: _aMudar ? null : _alternarServidor,
                ),
                if (_aMudar) const LinearProgressIndicator(),
                if (estado.erroServidor != null)
                  Text(
                    estado.erroServidor!,
                    style: TextStyle(color: tema.colorScheme.error),
                  ),
                if (estado.servidorLigado && estado.enderecoPublico != null) ...[
                  const SizedBox(height: 8),
                  const Text('O site usa este endereço:'),
                  Row(
                    children: [
                      Expanded(child: SelectableText(estado.enderecoPublico!)),
                      IconButton(
                        tooltip: 'Copiar',
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: estado.enderecoPublico!));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Endereço copiado.')),
                          );
                        },
                        icon: const Icon(Icons.copy),
                      ),
                    ],
                  ),
                  const Text('Gestão em /admin. Marcações dos clientes em /clientes.'),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
