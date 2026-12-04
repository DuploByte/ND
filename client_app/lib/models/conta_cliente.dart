class ContaCliente {
  const ContaCliente({
    required this.id,
    required this.nome,
    required this.email,
    required this.telefone,
    this.token,
    this.gestor = false,
  });

  final int id;
  final String nome;
  final String email;
  final String telefone;
  final String? token;
  final bool gestor;

  factory ContaCliente.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final gestor = map['gestor'];
    return ContaCliente(
      id: id is int ? id : int.parse('$id'),
      nome: map['nome'] as String,
      email: map['email'] as String,
      telefone: map['telefone'] as String,
      token: map['token'] as String?,
      gestor: gestor == true || gestor == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'email': email,
        'telefone': telefone,
        'gestor': gestor,
        if (token != null) 'token': token,
      };
}
