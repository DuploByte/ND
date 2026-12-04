class Staff {
  const Staff({
    required this.id,
    required this.nome,
    this.email,
    this.telefone,
    this.ativo = true,
  });

  final int id;
  final String nome;
  final String? email;
  final String? telefone;
  final bool ativo;

  factory Staff.fromMap(Map<String, dynamic> map) {
    return Staff(
      id: map['id'] as int,
      nome: map['nome'] as String,
      email: _texto(map['email']),
      telefone: _texto(map['telefone']),
      ativo: _ativo(map['ativo']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'email': email,
        'telefone': telefone,
        'ativo': ativo,
      };

  Map<String, dynamic> toJsonPublico() => {
        'id': id,
        'nome': nome,
      };
}

String? _texto(Object? valor) {
  if (valor is! String) return null;
  final limpo = valor.trim();
  return limpo.isEmpty ? null : limpo;
}

bool _ativo(Object? valor) {
  if (valor is bool) return valor;
  if (valor is num) return valor != 0;
  return true;
}
