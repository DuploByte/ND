class LocalClinica {
  static const nome = 'Nature Derme';
  static const morada = 'Rua do Município 149, Vila Verde';

  static const latitude = 41.6479989;
  static const longitude = -8.4375614;

  static String get mapaEmbutido {
    const margem = 0.0025;
    const sul = latitude - margem;
    const norte = latitude + margem;
    const oeste = longitude - margem;
    const este = longitude + margem;
    return 'https://www.openstreetmap.org/export/embed.html'
        '?bbox=$oeste,$sul,$este,$norte&layer=mapnik&marker=$latitude,$longitude';
  }

  static Uri get ligacao => Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(morada)}',
      );
}
