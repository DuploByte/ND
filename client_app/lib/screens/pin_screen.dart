import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/definicoes.dart';
import 'gestao/gestao_screen.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key, required this.criar});

  final bool criar;

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final _pin = TextEditingController();
  final _confirmar = TextEditingController();
  String? _erro;
  bool _aGuardar = false;

  @override
  void dispose() {
    _pin.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _submeter() async {
    final pin = _pin.text.trim();
    if (pin.length < 4) {
      setState(() => _erro = 'O PIN tem de ter pelo menos 4 dígitos.');
      return;
    }

    if (widget.criar) {
      if (pin != _confirmar.text.trim()) {
        setState(() => _erro = 'Os dois PIN não coincidem.');
        return;
      }
      setState(() {
        _aGuardar = true;
        _erro = null;
      });
      await Definicoes.guardarPin(pin);
    } else {
      final guardado = await Definicoes.pin();
      if (pin != guardado) {
        setState(() => _erro = 'PIN incorreto.');
        return;
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const GestaoScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.criar ? 'Criar PIN' : 'PIN da gestão')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.criar
                    ? 'Escolhe um PIN para a gestão da agenda neste dispositivo.'
                    : 'Introduz o PIN para abrir a gestão.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pin,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 8,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'PIN'),
                onSubmitted: (_) => _submeter(),
              ),
              if (widget.criar) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmar,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Confirmar PIN'),
                  onSubmitted: (_) => _submeter(),
                ),
              ],
              if (_erro != null) ...[
                const SizedBox(height: 8),
                Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _aGuardar ? null : _submeter,
                child: Text(widget.criar ? 'Guardar PIN' : 'Entrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
