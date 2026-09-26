import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/marcacao.dart';
import '../services/calendario_service.dart';
import '../services/mensagem_service.dart';

class SucessoScreen extends StatefulWidget {
  const SucessoScreen({super.key, required this.marcacao});

  final Marcacao marcacao;

  @override
  State<SucessoScreen> createState() => _SucessoScreenState();
}

class _SucessoScreenState extends State<SucessoScreen> {
  bool _ocupado = false;

  Future<void> _executar(Future<void> Function() acao, String? confirmacao) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await acao();
      if (!mounted || confirmacao == null) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(confirmacao)));
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Rect? _origem() {
    final objeto = context.findRenderObject();
    if (objeto is! RenderBox || !objeto.hasSize) return null;
    return objeto.localToGlobal(Offset.zero) & objeto.size;
  }

  @override
  Widget build(BuildContext context) {
    final marcacao = widget.marcacao;
    final dataFormatada = DateFormat('EEEE, d MMMM', 'pt_PT').format(marcacao.data);
    final temTelefone = marcacao.clienteTelefone != null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                const Icon(Icons.check_circle, color: Colors.green, size: 72),
                const SizedBox(height: 16),
                Text(
                  'Marcação confirmada',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '${marcacao.servicoNome} com ${marcacao.staffNome}\n'
                  '$dataFormatada às ${marcacao.horaInicioCurta}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  marcacao.clienteNome,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _ocupado
                      ? null
                      : () => _executar(
                            () => CalendarioService.adicionar(marcacao),
                            'Abri o calendário para guardares a marcação. Confirma lá para ficar gravada.',
                          ),
                  icon: const Icon(Icons.event),
                  label: const Text('Adicionar ao calendário'),
                ),
                if (temTelefone) ...[
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _ocupado
                        ? null
                        : () => _executar(
                              () => MensagemService.whatsapp(marcacao),
                              'Abri o WhatsApp com o aviso pronto a enviar.',
                            ),
                    icon: const Icon(Icons.chat),
                    label: const Text('Avisar por WhatsApp'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _ocupado
                        ? null
                        : () => _executar(
                              () => MensagemService.sms(marcacao),
                              'Abri as mensagens com o aviso pronto a enviar.',
                            ),
                    icon: const Icon(Icons.sms),
                    label: const Text('Avisar por SMS'),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _ocupado
                      ? null
                      : () => _executar(
                            () => MensagemService.partilhar(marcacao, origem: _origem()),
                            null,
                          ),
                  icon: const Icon(Icons.share),
                  label: const Text('Partilhar mensagem'),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Concluir'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
