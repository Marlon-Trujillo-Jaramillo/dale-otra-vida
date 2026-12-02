import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';
import 'package:dale_otra_vida_flutter/features/publish/publish_assistant.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sugerir', () {
    test('licuadora casi nueva que se regala', () {
      final s = PublishAssistant.sugerir(
        'licuadora oster casi nueva, la regalo',
      );
      expect(s.type, ListingType.donate);
      expect(s.category, Category.home);
      expect(s.condition, ItemCondition.asNew);
      expect(s.title, 'Licuadora oster');
      expect(s.price, isNull);
    });

    test('venta con precio en "mil" y en pesos', () {
      final a = PublishAssistant.sugerir('Vendo bicicleta de niño, 120 mil');
      expect(a.type, ListingType.sell);
      expect(a.price, 120000);
      expect(a.title, 'Bicicleta de niño');
      final b = PublishAssistant.sugerir(
        r'Se vende portátil Lenovo $850.000 buen estado',
      );
      expect(b.price, 850000);
      expect(b.category, Category.tech);
      expect(b.condition, ItemCondition.good);
    });

    test('intercambio y préstamo', () {
      expect(
        PublishAssistant.sugerir('Cambio chaqueta talla M por un buzo').type,
        ListingType.exchange,
      );
      final p = PublishAssistant.sugerir('Presto taladro por el fin de semana');
      expect(p.type, ListingType.lend);
      expect(p.category, Category.tools);
    });

    test('acentos y mayúsculas no importan', () {
      final s = PublishAssistant.sugerir('DONO SOFÁ y MESA de comedor');
      expect(s.type, ListingType.donate);
      expect(s.category, Category.furniture);
    });

    test('el precio solo se toma si es venta', () {
      expect(PublishAssistant.sugerir('Regalo 3 libros de 2019').price, isNull);
    });

    test('sin pistas no inventa nada', () {
      final s = PublishAssistant.sugerir('cosa');
      expect(s.type, isNull);
      expect(s.category, isNull);
      expect(s.title, 'Cosa');
      expect(PublishAssistant.sugerir('   ').vacia, isTrue);
    });

    test('el teléfono no pasa al título ni a la descripción', () {
      final s = PublishAssistant.sugerir(
        'Regalo ropa de bebé, llamar al 300 123 4567',
      );
      expect(s.description, isNot(contains('300')));
      expect(s.title, 'Ropa de bebé');
    });

    test('se va también la frase que presenta el dato', () {
      final s = PublishAssistant.sugerir(
        'Vendo licuadora Oster casi nueva, 80 mil. Escríbeme al 300 123 4567',
      );
      expect(s.description, 'Vendo licuadora Oster casi nueva, 80 mil.');
      final c = PublishAssistant.sugerir(
        'Regalo cuna de bebé, informes al correo ana@correo.com o al 3001234567. Recoger en Laureles',
      );
      expect(c.description, 'Regalo cuna de bebé. Recoger en Laureles');
    });
  });

  group('datosPersonales', () {
    test('celular con y sin separadores, y con +57', () {
      for (final t in ['3001234567', '300 123 4567', '+57 310-555-12-34']) {
        expect(PublishAssistant.datosPersonales('escríbeme al $t'), [
          'un número de teléfono',
        ], reason: t);
      }
    });

    test('correo y dirección', () {
      final avisos = PublishAssistant.datosPersonales(
        'Recoger en Calle 45 # 70-12, o escribe a ana@correo.com',
      );
      expect(avisos, containsAll(['un correo', 'una dirección']));
    });

    test('precios y tallas no son teléfonos', () {
      expect(
        PublishAssistant.datosPersonales(
          r'Vendo a $120.000, talla 38, año 2021',
        ),
        isEmpty,
      );
    });
  });
}
