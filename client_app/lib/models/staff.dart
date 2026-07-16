class Staff {
  final int id;
  final String nome;
  final String? email;
  final String? telefone;

  Staff({
    required this.id,
    required this.nome,
    this.email,
    this.telefone,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'],
      nome: json['nome'],
      email: json['email'],
      telefone: json['telefone'],
    );
  }
}
