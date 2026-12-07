import 'package:flutter/material.dart';

class MarcaNd extends StatelessWidget {
  const MarcaNd({super.key, this.compacto = false});

  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final claro = tema.brightness == Brightness.light;
    final tinta = claro ? const Color(0xFF1A1A1A) : const Color(0xFFF6F3F2);
    final alturaEcra = MediaQuery.sizeOf(context).height;
    final alturaLogo = compacto ? 84.0 : (alturaEcra < 740 ? 128.0 : 210.0);

    return Column(
      children: [
        Image.asset(
          claro ? 'assets/logo_preto.png' : 'assets/logo_branco.png',
          height: alturaLogo,
          fit: BoxFit.contain,
          semanticLabel: 'Nature Derme',
        ),
        SizedBox(height: compacto ? 6 : 10),
        Text(
          'Nature Derme',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compacto ? 14 : 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.1,
            color: tinta,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'ESTÉTICA',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compacto ? 11 : 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 3.4,
            color: tema.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
