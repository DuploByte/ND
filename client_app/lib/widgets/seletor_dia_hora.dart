import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SeletorDiaHora extends StatelessWidget {
  const SeletorDiaHora({
    super.key,
    required this.dias,
    required this.dia,
    required this.hora,
    required this.horas,
    required this.aCarregar,
    required this.aoEscolherDia,
    required this.aoEscolherHora,
    this.mensagemVazia = 'Não há horas livres neste dia.',
  });

  final List<DateTime> dias;
  final DateTime dia;
  final String? hora;
  final List<String>? horas;
  final bool aCarregar;
  final ValueChanged<DateTime> aoEscolherDia;
  final ValueChanged<String> aoEscolherHora;
  final String mensagemVazia;

  static bool mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = tema.colorScheme;
    final claro = tema.brightness == Brightness.light;
    final diasPainel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Cabeca(texto: 'Dia'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            itemCount: dias.length,
            itemBuilder: (context, index) {
              final item = dias[index];
              return _Dia(
                dia: item,
                selecionado: mesmoDia(item, dia),
                onTap: () => aoEscolherDia(item),
              );
            },
          ),
        ),
      ],
    );
    final horasColuna = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Cabeca(texto: 'Hora'),
        Expanded(child: _horasPainel(context)),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: claro ? const Color(0xFFF0ECEA) : const Color(0xFF1A1718),
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final estreito = constraints.maxWidth < 520;
          if (estreito) {
            return Column(
              children: [
                Expanded(child: diasPainel),
                Divider(height: 1, color: cor.outlineVariant),
                Expanded(child: horasColuna),
              ],
            );
          }
          return Row(
            children: [
              SizedBox(width: 156, child: diasPainel),
              VerticalDivider(width: 1, color: cor.outlineVariant),
              Expanded(child: horasColuna),
            ],
          );
        },
      ),
    );
  }

  Widget _horasPainel(BuildContext context) {
    if (aCarregar) {
      return const Center(child: CircularProgressIndicator());
    }
    final lista = horas ?? const <String>[];
    if (lista.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            mensagemVazia,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final item = lista[index];
        return _Hora(
          hora: item.substring(0, 5),
          selecionada: hora == item,
          onTap: () => aoEscolherHora(item),
        );
      },
    );
  }
}

class _Cabeca extends StatelessWidget {
  const _Cabeca({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0.4,
            ),
      ),
    );
  }
}

class _Dia extends StatelessWidget {
  const _Dia({required this.dia, required this.selecionado, required this.onTap});

  final DateTime dia;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    final semana = DateFormat('EEE', 'pt_PT').format(dia).replaceAll('.', '');
    final mes = DateFormat('MMM', 'pt_PT').format(dia).replaceAll('.', '');
    final claro = Theme.of(context).brightness == Brightness.light;
    final fundo = selecionado ? cor.primary : (claro ? Colors.white : cor.surfaceContainerHigh);
    final tinta = selecionado ? cor.onPrimary : cor.onSurface;
    final suave = selecionado ? cor.onPrimary.withValues(alpha: 0.82) : cor.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: fundo,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(semana.toUpperCase(), style: TextStyle(fontSize: 11, color: suave)),
                Text(
                  '${dia.day} $mes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: tinta),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hora extends StatelessWidget {
  const _Hora({required this.hora, required this.selecionada, required this.onTap});

  final String hora;
  final bool selecionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selecionada
            ? cor.primary
            : (Theme.of(context).brightness == Brightness.light ? Colors.white : cor.surfaceContainerHigh),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hora,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: selecionada ? cor.onPrimary : cor.onSurface,
                    ),
                  ),
                ),
                if (selecionada) Icon(Icons.check, size: 18, color: cor.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
