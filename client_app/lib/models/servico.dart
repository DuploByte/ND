class Servico {
  const Servico({
    required this.id,
    required this.nome,
    required this.duracaoMinutos,
    this.preco,
    this.ativo = true,
  });

  final int id;
  final String nome;
  final int duracaoMinutos;
  final double? preco;
  final bool ativo;

  factory Servico.fromMap(Map<String, dynamic> map) {
    return Servico(
      id: map['id'] as int,
      nome: map['nome'] as String,
      duracaoMinutos: map['duracao_minutos'] as int,
      preco: (map['preco'] as num?)?.toDouble(),
      ativo: _ativo(map['ativo']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'duracao_minutos': duracaoMinutos,
        'preco': preco,
        'ativo': ativo,
      };
}

bool _ativo(Object? valor) {
  if (valor is bool) return valor;
  if (valor is num) return valor != 0;
  return true;
}
