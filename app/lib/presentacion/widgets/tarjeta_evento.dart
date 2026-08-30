import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../dominio/entidades/evento_impacto.dart';

Color colorSeveridad(Severidad severidad) => switch (severidad) {
      Severidad.leve => Colors.green,
      Severidad.moderado => Colors.orange,
      Severidad.fuerte => Colors.red,
    };

class TarjetaEvento extends StatelessWidget {
  final EventoImpacto evento;
  const TarjetaEvento({super.key, required this.evento});

  @override
  Widget build(BuildContext context) {
    final formato = DateFormat('dd/MM/yyyy HH:mm:ss');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorSeveridad(evento.severidad),
        child: Text(evento.magnitud.toStringAsFixed(0), style: const TextStyle(fontSize: 12)),
      ),
      title: Text('${evento.severidad.texto} · ${evento.magnitud.toStringAsFixed(2)} m/s²'),
      subtitle: Text(
        [
          formato.format(evento.ocurridoEn.toLocal()),
          if (evento.latitud != null) '${evento.latitud!.toStringAsFixed(5)}, ${evento.longitud!.toStringAsFixed(5)}',
        ].join(' · '),
      ),
      trailing: Icon(
        evento.sincronizado ? Icons.cloud_done : Icons.cloud_upload_outlined,
        color: evento.sincronizado ? Colors.blueGrey : Colors.grey,
      ),
    );
  }
}
