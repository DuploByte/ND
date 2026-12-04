import 'package:flutter/foundation.dart';

class LembreteEstado extends ChangeNotifier {
  LembreteEstado._();

  static final instancia = LembreteEstado._();

  String aviso = 'Saem sozinhos por email enquanto o site estiver no ar.';

  void definir(String texto) {
    if (aviso == texto) return;
    aviso = texto;
    notifyListeners();
  }
}
