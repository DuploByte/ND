import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/agenda_exception.dart';
import '../models/marcacao.dart';
import '../util/telefone.dart';
import '../util/texto_marcacao.dart';

class MensagemService {
  static Future<void> whatsapp(Marcacao marcacao) async {
    final telefone = marcacao.clienteTelefone;
    if (telefone == null) {
      throw AgendaException('Esta marcação não tem telefone.');
    }
    final numero = numeroWhatsapp(telefone);
    if (numero == null) {
      throw AgendaException('O telefone não parece válido para o WhatsApp.');
    }
    final uri = Uri.parse(
      'https://wa.me/$numero?text=${Uri.encodeComponent(textoMarcacao(marcacao))}',
    );
    await _abrir(uri, 'Não foi possível abrir o WhatsApp.');
  }

  static Future<void> sms(Marcacao marcacao) async {
    final telefone = marcacao.clienteTelefone;
    if (telefone == null) {
      throw AgendaException('Esta marcação não tem telefone.');
    }
    final numero = numeroSms(telefone);
    if (numero == null) {
      throw AgendaException('O telefone não parece válido.');
    }
    final texto = Uri.encodeComponent(textoMarcacao(marcacao));
    final uri = Uri.parse(
      Platform.isIOS ? 'sms:$numero&body=$texto' : 'sms:$numero?body=$texto',
    );
    await _abrir(uri, 'Não foi possível abrir as mensagens neste dispositivo.');
  }

  static Future<void> partilhar(Marcacao marcacao, {Rect? origem}) async {
    await Share.share(
      textoMarcacao(marcacao),
      sharePositionOrigin: origem ?? const Rect.fromLTWH(1, 1, 1, 1),
    );
  }

  static Future<void> _abrir(Uri uri, String erro) async {
    final abriu = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!abriu) throw AgendaException(erro);
  }
}
