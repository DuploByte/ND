String soDigitos(String telefone) => telefone.replaceAll(RegExp(r'\D'), '');

/// Número internacional sem "+", pronto para wa.me.
/// Telemóveis e fixos portugueses de 9 dígitos ganham o indicativo 351.
String? numeroWhatsapp(String telefone) {
  var numero = soDigitos(telefone);
  if (numero.startsWith('00')) {
    numero = numero.substring(2);
  }
  if (RegExp(r'^[29]\d{8}$').hasMatch(numero)) {
    return '351$numero';
  }
  if (RegExp(r'^\d{10,15}$').hasMatch(numero)) {
    return numero;
  }
  return null;
}

String? numeroSms(String telefone) {
  final whatsapp = numeroWhatsapp(telefone);
  if (whatsapp != null) return '+$whatsapp';
  final digitos = soDigitos(telefone);
  if (digitos.length < 8) return null;
  return '+$digitos';
}
