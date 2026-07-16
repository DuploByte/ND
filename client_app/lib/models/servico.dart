class Servico {
  final int id;
  final String nome;
  final int duracaoMinutos;
  final double? preco;

  Servico({
    required this.id,
    required this.nome,
    required this.duracaoMinutos,
    this.preco,
  });

  factory Servico.fromJson(Map<String, dynamic> json) {
    return Servico(
      id: json['id'],
      nome: json['nome'],
      duracaoMinutos: json['duracao_minutos'],
      preco: (json['preco'] as num?)?.toDouble(),
    );
  }
}
