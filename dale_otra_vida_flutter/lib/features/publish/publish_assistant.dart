import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';

/// Lo que el asistente propone a partir de una frase como
/// "licuadora oster casi nueva, la regalo". Todo es opcional: solo se llena
/// lo que se pudo deducir y la persona revisa antes de publicar.
class SugerenciaPublicacion {
  const SugerenciaPublicacion({
    this.type,
    this.category,
    this.condition,
    this.price,
    this.title = '',
    this.description = '',
  });

  final ListingType? type;
  final Category? category;
  final ItemCondition? condition;

  /// COP, solo para ventas.
  final int? price;
  final String title;
  final String description;

  bool get vacia =>
      type == null &&
      category == null &&
      condition == null &&
      price == null &&
      title.isEmpty;
}

/// Asistente para publicar, por reglas: corre en el teléfono, sin internet y
/// sin enviar el texto a nadie.
abstract final class PublishAssistant {
  static SugerenciaPublicacion sugerir(String texto) {
    final limpio = texto.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpio.isEmpty) return const SugerenciaPublicacion();
    final n = _normalizar(limpio);
    final type = _tipo(n);
    return SugerenciaPublicacion(
      type: type,
      category: _categoria(n),
      condition: _estado(n),
      price: type == ListingType.sell ? _precio(n) : null,
      title: _titulo(limpio),
      description: _primeraMayuscula(_sinDatosPersonales(limpio)),
    );
  }

  /// Avisos si el texto trae datos que no deberían publicarse (se acuerdan
  /// por el chat de la app).
  static List<String> datosPersonales(String texto) {
    final avisos = <String>[];
    if (_telefono.hasMatch(texto)) {
      avisos.add('un número de teléfono');
    }
    if (_correo.hasMatch(texto)) avisos.add('un correo');
    if (_direccion.hasMatch(_normalizar(texto))) avisos.add('una dirección');
    return avisos;
  }

  // ── Reglas ────────────────────────────────────────────────────────────────

  // Celulares colombianos (10 dígitos que empiezan por 3), con o sin +57 y
  // separadores. Los fijos de 7 dígitos se confunden con precios: no se miran.
  static final _telefono = RegExp(
    r'(\+?57[\s.-]?)?\b3\d{2}[\s.-]?\d{3}[\s.-]?\d{2}[\s.-]?\d{2}\b',
  );
  static final _correo = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
  static final _direccion = RegExp(
    r'\b(calle|cl|carrera|cra|kr|cr|diagonal|dg|transversal|tv|avenida|av)\.?\s*\d+\w?\s*(#|no\.?|n°)\s*\d+',
  );

  static const _tipos = <ListingType, List<String>>{
    ListingType.donate: [
      'regalo', 'la regalo', 'lo regalo', 'los regalo', 'las regalo', //
      'regala', 'dono', 'donar', 'donacion', 'gratis', 'obsequio', //
      'sin costo', 'se regala',
    ],
    ListingType.exchange: [
      'cambio', 'intercambio', 'cambiar', 'intercambiar', 'permuto', //
      'por algo', 'a cambio',
    ],
    ListingType.lend: [
      'presto',
      'prestar',
      'prestamo',
      'se presta',
      'la presto',
    ],
    ListingType.sell: ['vendo', 'venta', 'se vende', 'precio', r'$', 'lucas'],
  };

  static const _categorias = <Category, List<String>>{
    Category.food: [
      'comida', 'mercado', 'arroz', 'frijol', 'lentejas', 'pan', 'leche', //
      'fruta', 'frutas', 'verdura', 'alimento', 'alimentos', 'enlatado', //
      'atun', 'panela', 'huevos', 'almuerzo',
    ],
    Category.clothes: [
      'ropa', 'camisa', 'camiseta', 'pantalon', 'jean', 'zapatos', 'tenis', //
      'vestido', 'chaqueta', 'buzo', 'saco', 'falda', 'uniforme', 'talla',
    ],
    Category.books: ['libro', 'libros', 'novela', 'revista', 'enciclopedia'],
    Category.furniture: [
      'silla', 'mesa', 'sofa', 'cama', 'colchon', 'escritorio', 'armario', //
      'closet', 'nochero', 'estante', 'biblioteca', 'comedor', 'cajonero',
    ],
    Category.toys: [
      'juguete', 'juguetes', 'muneca', 'lego', 'peluche', 'carrito', //
      'rompecabezas', 'triciclo', 'patineta', 'balon',
    ],
    Category.tech: [
      'celular', 'telefono', 'portatil', 'computador', 'tablet', 'televisor', //
      'tv', 'audifonos', 'cargador', 'consola', 'monitor', 'impresora', //
      'teclado', 'mouse', 'parlante',
    ],
    Category.tools: [
      'taladro', 'martillo', 'herramienta', 'herramientas', 'destornillador', //
      'escalera', 'pulidora', 'serrucho', 'alicate', 'llave inglesa',
    ],
    Category.home: [
      'licuadora', 'olla', 'ollas', 'sarten', 'plato', 'platos', 'vajilla', //
      'lampara', 'cortina', 'nevera', 'estufa', 'microondas', 'ventilador', //
      'plancha', 'cobija', 'sabanas', 'toalla', 'cafetera', 'arrocera',
    ],
    Category.supplies: [
      'cuaderno', 'cuadernos', 'utiles', 'colores', 'lapices', 'morral', //
      'maleta', 'cartuchera', 'calculadora',
    ],
  };

  static const _estados = <ItemCondition, List<String>>{
    ItemCondition.asNew: [
      'nuevo', 'nueva', 'sin usar', 'en caja', 'casi nuevo', 'casi nueva', //
      'como nuevo', 'como nueva', 'sin estrenar',
    ],
    ItemCondition.good: [
      'buen estado', 'funciona bien', 'poco uso', 'bien cuidado', //
      'bien cuidada', 'funcionando',
    ],
    ItemCondition.used: ['usado', 'usada', 'desgastado', 'detalles', 'rayado'],
  };

  /// Frases que describen la intención y no el objeto: se quitan del título.
  static final _ruido = RegExp(
    r'\b(la|lo|los|las|se)?\s*(regalo|regala|dono|vendo|vende|presto|presta|cambio|intercambio|permuto)\b'
    r'|\b(gratis|sin costo|a cambio de .*|por algo .*|en venta)\b'
    r'|\$\s?[\d.]+|\b[\d.]+\s?(mil|lucas)\b'
    r'|\b(casi nuev[oa]|como nuev[oa]|sin usar|en buen estado|buen estado|poco uso|usad[oa])\b',
    caseSensitive: false,
  );

  static ListingType? _tipo(String n) {
    for (final MapEntry(key: tipo, value: claves) in _tipos.entries) {
      if (claves.any((k) => _contiene(n, k))) return tipo;
    }
    return null;
  }

  static Category? _categoria(String n) {
    Category? mejor;
    var puntos = 0;
    for (final MapEntry(key: cat, value: claves) in _categorias.entries) {
      final p = claves.where((k) => _contiene(n, k)).length;
      if (p > puntos) {
        mejor = cat;
        puntos = p;
      }
    }
    return mejor;
  }

  static ItemCondition? _estado(String n) {
    for (final MapEntry(key: estado, value: claves) in _estados.entries) {
      if (claves.any((k) => _contiene(n, k))) return estado;
    }
    return null;
  }

  static int? _precio(String n) {
    final mil = RegExp(r'(\d+(?:[.,]\d+)?)\s?(mil|lucas)\b').firstMatch(n);
    if (mil != null) {
      return (double.parse(mil.group(1)!.replaceAll(',', '.')) * 1000).round();
    }
    final numero = RegExp(r'\$?\s?(\d{1,3}(?:\.\d{3})+|\d{4,})').firstMatch(n);
    if (numero != null) return int.parse(numero.group(1)!.replaceAll('.', ''));
    return null;
  }

  static String _titulo(String texto) {
    final primera = _sinDatosPersonales(texto).split(RegExp(r'[,.;!\n]')).first;
    var t = primera
        .replaceAll(_ruido, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (t.length < 3) t = primera.trim();
    if (t.length > 80) t = '${t.substring(0, 77).trimRight()}…';
    return _primeraMayuscula(t);
  }

  /// "Escríbeme al", "llamar al", "WhatsApp:"… justo antes del dato.
  static final _antesDelDato = RegExp(
    r'(?:\b(?:escr[ií]b[ae]me|ll[aá]ma(?:me)?|llamar|whats?app|wasap|'
    r'cel(?:ular)?|n[uú]mero|contacto|informes|correo|al|por|o|me|a)\b'
    r'[\s:]*){1,4}$',
    caseSensitive: false,
  );

  static String _sinDatosPersonales(String t) {
    var r = t;
    for (final re in [_telefono, _correo]) {
      r = r.replaceAllMapped(re, (m) => '\u0000');
    }
    // Quita el dato y la frase que lo presenta ("escríbeme al …").
    r = r
        .split('\u0000')
        .map((parte) => parte.replaceAll(_antesDelDato, ''))
        .join(' ');
    return r
        .replaceAllMapped(RegExp(r'\s+([.,;])'), (m) => m[1]!)
        .replaceAll(RegExp(r'[.,;]\s*[.,;]'), '.')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceAll(RegExp(r'[,;:]$'), '');
  }

  static bool _contiene(String n, String clave) {
    if (clave == r'$') return n.contains(r'$');
    return RegExp(
      '(^|[^a-z0-9])${RegExp.escape(clave)}(\$|[^a-z0-9])',
    ).hasMatch(n);
  }

  static String _primeraMayuscula(String t) =>
      t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

  static String _normalizar(String t) {
    const de = 'áéíóúüñÁÉÍÓÚÜÑ';
    const a = 'aeiouunAEIOUUN';
    final b = StringBuffer();
    for (final ch in t.split('')) {
      final i = de.indexOf(ch);
      b.write(i >= 0 ? a[i] : ch);
    }
    return b.toString().toLowerCase();
  }
}
