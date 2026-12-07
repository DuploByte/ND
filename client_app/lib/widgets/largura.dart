import 'package:flutter/material.dart';

class Largura extends StatelessWidget {
  const Largura({super.key, required this.child, this.maxima = 720});

  final Widget child;
  final double maxima;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final largura = constraints.maxWidth.clamp(0, maxima).toDouble();
          final altura = constraints.maxHeight;
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: largura,
              height: altura.isFinite ? altura : null,
              child: child,
            ),
          );
        },
      ),
    );
  }
}
