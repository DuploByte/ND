import 'package:client_app/data/lembrete_regras.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final inicio = DateTime(2026, 9, 28, 10);

  test('envia quando falta menos do que a antecedência', () {
    expect(
      deveEnviarLembrete(
        inicio: inicio,
        agora: DateTime(2026, 9, 27, 10),
        antecedencia: const Duration(hours: 24),
        cancelada: false,
        registo: null,
      ),
      isTrue,
    );
  });

  test('espera se ainda falta mais do que a antecedência', () {
    expect(
      deveEnviarLembrete(
        inicio: inicio,
        agora: DateTime(2026, 9, 27, 9, 59),
        antecedencia: const Duration(hours: 24),
        cancelada: false,
        registo: null,
      ),
      isFalse,
    );
  });

  test('não repete um lembrete já enviado nem uma marcação cancelada', () {
    const enviado = RegistoLembrete(enviadoEm: null, ultimaTentativa: null, tentativas: 0);
    expect(
      deveEnviarLembrete(
        inicio: inicio,
        agora: DateTime(2026, 9, 27, 12),
        antecedencia: const Duration(hours: 24),
        cancelada: true,
        registo: null,
      ),
      isFalse,
    );
    expect(
      deveEnviarLembrete(
        inicio: inicio,
        agora: DateTime(2026, 9, 27, 12),
        antecedencia: const Duration(hours: 24),
        cancelada: false,
        registo: RegistoLembrete(
          enviadoEm: DateTime(2026, 9, 27, 10),
          ultimaTentativa: null,
          tentativas: 0,
        ),
      ),
      isFalse,
    );
    expect(enviado.enviado, isFalse);
  });

  test('não envia depois da hora nem após três falhas', () {
    expect(
      deveEnviarLembrete(
        inicio: inicio,
        agora: DateTime(2026, 9, 28, 10),
        antecedencia: const Duration(hours: 24),
        cancelada: false,
        registo: null,
      ),
      isFalse,
    );
    expect(
      deveEnviarLembrete(
        inicio: inicio,
        agora: DateTime(2026, 9, 27, 18),
        antecedencia: const Duration(hours: 24),
        cancelada: false,
        registo: const RegistoLembrete(enviadoEm: null, ultimaTentativa: null, tentativas: 3),
      ),
      isFalse,
    );
  });
}
