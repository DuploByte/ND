import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/servico_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_PT', null);
  runApp(const NDApp());
}

class NDApp extends StatelessWidget {
  const NDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nature Derme',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6D53)),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const ServicoScreen(),
    );
  }
}
