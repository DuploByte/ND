import 'package:client_app/data/slots.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final segunda = DateTime(2026, 9, 28);
  final blocos = [
    const BlocoTrabalho(diaSemana: 0, inicioMinutos: 9 * 60, fimMinutos: 12 * 60),
  ];

  test('gera horas de 5 em 5 minutos dentro do expediente', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 20,
      dia: segunda,
      blocos: const [
        BlocoTrabalho(diaSemana: 0, inicioMinutos: 14 * 60, fimMinutos: 14 * 60 + 50),
      ],
      ocupados: const [],
      agora: DateTime(2026, 9, 27),
    );
    expect(slots.first, '14:00:00');
    expect(slots[1], '14:05:00');
    expect(slots.last, '14:30:00');
    expect(slots, hasLength(7));
  });

  test('um serviço de 20 minutos fecha os quadrados até ao fim', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 20,
      dia: segunda,
      blocos: const [
        BlocoTrabalho(diaSemana: 0, inicioMinutos: 14 * 60, fimMinutos: 15 * 60),
      ],
      ocupados: const [
        IntervaloOcupado(inicioMinutos: 14 * 60, fimMinutos: 14 * 60 + 20),
      ],
      agora: DateTime(2026, 9, 27),
    );
    expect(slots.first, '14:20:00');
    expect(slots, isNot(contains('14:00:00')));
    expect(slots, isNot(contains('14:15:00')));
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
    expect(slots, contains('09:00:00'));
    expect(slots, contains('11:00:00'));
    expect(slots, isNot(contains('09:30:00')));
    expect(slots, isNot(contains('10:00:00')));
  });

  test('ignora horas que já passaram', () {
    final slots = calcularSlotsLivres(
      duracaoMinutos: 60,
      dia: segunda,
      blocos: blocos,
      ocupados: const [],
      agora: DateTime(2026, 9, 28, 10, 30),
    );
    expect(slots.first, '10:30:00');
    expect(slots, isNot(contains('10:25:00')));
    expect(slots.last, '11:00:00');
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
