import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../estado/agenda_estado.dart';
import '../../services/definicoes.dart';
import '../../util/url_agenda.dart';
import '../../widgets/largura.dart';
import 'horarios_gestao_screen.dart';
import 'marcacoes_gestao_screen.dart';
import 'servicos_gestao_screen.dart';
import 'staff_gestao_screen.dart';

class GestaoScreen extends StatefulWidget {
  const GestaoScreen({super.key});

  @override
  State<GestaoScreen> createState() => _GestaoScreenState();
}

class _GestaoScreenState extends State<GestaoScreen> {
  final _token = TextEditingController();
  final _endereco = TextEditingController();
  bool _aMudar = false;

  @override
  void initState() {
    super.initState();
    _lerPublicacao();
  }

  Future<void> _lerPublicacao() async {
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
      if (ligar) {
        final url = normalizarUrlPublico(_endereco.text);
        if (url == null || _token.text.trim().isEmpty) {
          _aviso('Preenche o token e o endereço público.');
          return;
        }
        _endereco.text = url;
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

  Future<void> _alterarPin() async {
    final alterou = await showDialog<bool>(
      context: context,
      builder: (_) => const _DialogoAlterarPin(),
    );
    if (alterou == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN atualizado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestão')),
      body: Largura(
        child: ListenableBuilder(
          listenable: AgendaEstado.instancia,
          builder: (context, _) {
            final estado = AgendaEstado.instancia;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _Atalho(
                  icone: Icons.person,
                  titulo: 'Profissionais',
                  destino: StaffGestaoScreen(),
                ),
                const _Atalho(
                  icone: Icons.spa,
                  titulo: 'Serviços',
                  destino: ServicosGestaoScreen(),
                ),
                const _Atalho(
                  icone: Icons.schedule,
                  titulo: 'Horários',
                  destino: HorariosGestaoScreen(),
                ),
                const _Atalho(
                  icone: Icons.event_note,
                  titulo: 'Marcações',
                  destino: MarcacoesGestaoScreen(),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Marcações de qualquer sítio',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Os clientes marcam no telemóvel, em qualquer país. Os dados ficam neste computador, por isso ele tem de ficar ligado.\n\n'
                          '1. Cria uma conta grátis em ngrok.com\n'
                          '2. Copia o authtoken e o domínio grátis (acaba em ngrok-free.dev)\n'
                          '3. Cola-os aqui e liga a opção\n\n'
                          'Ignora o passo 4 do ngrok. O policy.yaml com login Google impede os clientes de marcar.',
                        ),
                        const SizedBox(height: 12),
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
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        if (estado.servidorLigado && estado.enderecoPublico != null) ...[
                          const SizedBox(height: 8),
                          const Text('Os telemóveis usam este endereço:'),
                          Row(
                            children: [
                              Expanded(child: SelectableText(estado.enderecoPublico!)),
                              IconButton(
                                tooltip: 'Copiar',
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: estado.enderecoPublico!),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Endereço copiado.')),
                                  );
                                },
                                icon: const Icon(Icons.copy),
                              ),
                            ],
                          ),
                          const Text(
                            'A vista do cliente fica para depois. Enquanto isso, as marcações criam-se aqui no computador.',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _alterarPin,
                    child: const Text('Alterar PIN'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho({required this.icone, required this.titulo, required this.destino});

  final IconData icone;
  final String titulo;
  final Widget destino;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => destino));
        },
      ),
    );
  }
}

class _DialogoAlterarPin extends StatefulWidget {
  const _DialogoAlterarPin();

  @override
  State<_DialogoAlterarPin> createState() => _DialogoAlterarPinState();
}

class _DialogoAlterarPinState extends State<_DialogoAlterarPin> {
  final _atual = TextEditingController();
  final _novo = TextEditingController();
  final _confirmar = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _atual.dispose();
    _novo.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final guardado = await Definicoes.pin();
    if (_atual.text.trim() != guardado) {
      setState(() => _erro = 'O PIN atual não coincide.');
      return;
    }
    final novo = _novo.text.trim();
    if (novo.length < 4) {
      setState(() => _erro = 'O PIN novo tem de ter pelo menos 4 dígitos.');
      return;
    }
    if (novo != _confirmar.text.trim()) {
      setState(() => _erro = 'A confirmação não coincide com o PIN novo.');
      return;
    }
    await Definicoes.guardarPin(novo);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Alterar PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _atual,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'PIN atual'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _novo,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'PIN novo'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmar,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Confirmar PIN novo'),
          ),
          if (_erro != null) ...[
            const SizedBox(height: 8),
            Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
