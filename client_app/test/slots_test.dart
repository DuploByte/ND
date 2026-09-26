import 'package:client_app/data/slots.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final segunda = DateTime(2026, 9, 28);
  final blocos = [
    const BlocoTrabalho(diaSemana: 0, inicioMinutos: 9 * 60, fimMinutos: 12 * 60),
  ];

  test('gera slots alinhados à duração', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 60,
      dia: segunda,
      blocos: blocos,
      ocupados: const [],
      agora: DateTime(2026, 9, 27),
    );
    expect(slots, ['09:00:00', '10:00:00', '11:00:00']);
  });

  test('retira horários que se sobrepõem a uma marcação', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 60,
      dia: segunda,
      blocos: blocos,
      ocupados: const [
        IntervaloOcupado(inicioMinutos: 9 * 60 + 30, fimMinutos: 10 * 60 + 30),
      ],
      agora: DateTime(2026, 9, 27),
    );
    expect(slots, ['11:00:00']);
  });

  test('ignora horas que já passaram', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 60,
      dia: segunda,
      blocos: blocos,
      ocupados: const [],
      agora: DateTime(2026, 9, 28, 10, 30),
    );
    expect(slots, ['11:00:00']);
  });

  test('dia sem expediente fica vazio', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 60,
      dia: DateTime(2026, 9, 29),
      blocos: blocos,
      ocupados: const [],
      agora: DateTime(2026, 9, 27),
    );
    expect(slots, isEmpty);
  });
}
