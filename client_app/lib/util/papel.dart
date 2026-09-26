import 'dart:io';

/// A gestão corre no Windows. A marcação corre no telemóvel.
bool get eGestorWindows => Platform.isWindows;

bool get eClienteTelefone => Platform.isAndroid || Platform.isIOS;
