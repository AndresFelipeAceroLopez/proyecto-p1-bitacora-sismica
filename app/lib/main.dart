import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentacion/paginas/pagina_bitacora.dart';

void main() {
  runApp(const ProviderScope(child: AppBitacoraSismica()));
}

class AppBitacoraSismica extends StatelessWidget {
  const AppBitacoraSismica({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bitacora sismica CEET',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const PaginaBitacora(),
    );
  }
}
