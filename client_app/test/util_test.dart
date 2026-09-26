import 'package:client_app/util/ics.dart';
import 'package:client_app/util/telefone.dart';
import 'package:client_app/util/url_agenda.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normaliza telefones portugueses', () {
    expect(numeroWhatsapp('91 234 56 78'), '351912345678');
    expect(numeroWhatsapp('+351912345678'), '351912345678');
    expect(numeroWhatsapp('00351912345678'), '351912345678');
    expect(numeroWhatsapp('abc'), isNull);
    expect(numeroSms('912345678'), '+351912345678');
  });

  test('normaliza o endereço da agenda', () {
    expect(normalizarUrlAgenda('192.168.1.10:8080'), 'http://192.168.1.10:8080');
    expect(
      normalizarUrlAgenda('http://192.168.1.10:8080/booking'),
      'http://192.168.1.10:8080',
    );
    expect(normalizarUrlAgenda('   '), isNull);
    expect(
      normalizarUrlPublico('nome.ngrok-free.dev'),
      'https://nome.ngrok-free.dev',
    );
  });

  test('o ficheiro de calendário inclui lembrete de 24 horas', () {
    final ics = gerarIcs(
      id: 4,
      titulo: 'Nature Derme — Limpeza',
      descricao: 'Com Ana',
      inicio: DateTime(2026, 9, 28, 15, 0),
      fim: DateTime(2026, 9, 28, 16, 0),
    );
    expect(ics.contains('DTSTART:20260928T150000'), isTrue);
    expect(ics.contains('DTEND:20260928T160000'), isTrue);
    expect(ics.contains('TRIGGER:-PT24H'), isTrue);
    expect(ics.contains('SUMMARY:Nature Derme — Limpeza'), isTrue);
  });
}
