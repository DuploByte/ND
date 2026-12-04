import 'package:client_app/data/resumo_cliente.dart';
import 'package:client_app/models/marcacao.dart';
import 'package:flutter_test/flutter_test.dart';

Marcacao _marcacao({
  required int id,
  required String staff,
  required String data,
  required String hora,
  String estado = 'confirmada',
}) {
  return Marcacao(
    id: id,
    clienteNome: 'Ana',
    staffId: 1,
    servicoId: 1,
    staffNome: staff,
    servicoNome: 'Tratamento',
    duracaoMinutos: 60,
    data: DateTime.parse(data),
    horaInicio: hora,
    horaFim: '11:00:00',
    estado: estado,
  );
}

void main() {
  final agora = DateTime(2026, 10, 4, 12);

  test('separa agendadas, efetuadas e canceladas', () {
    final resumo = resumirMarcacoes([
      _marcacao(id: 1, staff: 'Lucia', data: '2026-10-05', hora: '10:00:00'),
      _marcacao(id: 2, staff: 'Lucia', data: '2026-10-01', hora: '10:00:00'),
      _marcacao(id: 3, staff: 'Vera', data: '2026-10-02', hora: '10:00:00', estado: 'cancelada'),
    ], agora);

    expect(resumo.agendadas, 1);
    expect(resumo.efetuadas, 1);
    expect(resumo.canceladas, 1);
    expect(resumo.profissional, 'Lucia');
    expect(resumo.vezes, 2);
  });

  test('em empate fica quem marcou mais recentemente', () {
    final resumo = resumirMarcacoes([
      _marcacao(id: 1, staff: 'Vera', data: '2026-09-01', hora: '10:00:00'),
      _marcacao(id: 2, staff: 'Lucia', data: '2026-09-20', hora: '10:00:00'),
    ], agora);

    expect(resumo.profissional, 'Lucia');
    expect(resumo.vezes, 1);
  });

  test('junta os nomes dos profissionais', () {
    expect(textoProfissionais(['Lucia', 'Vera']), 'Lucia e Vera');
    expect(textoProfissionais(['Lucia']), 'Lucia');
  });
}
