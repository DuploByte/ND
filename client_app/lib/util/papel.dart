import 'dart:io';

/// A gestão corre no Windows. A marcação corre no Android.
bool get eGestorWindows => Platform.isWindows;

bool get eClienteTelefone => Platform.isAndroid;
