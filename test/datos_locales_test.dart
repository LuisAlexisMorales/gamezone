import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gamezone/screens/perfil_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamezone/models/videojuego.dart';
import 'package:gamezone/services/datos_locales_service.dart';
import 'package:gamezone/services/favoritos_service.dart';

void main() {
  final juego = Videojuego(
    id: 7,
    nombre: 'Juego',
    genero: 'RPG',
    plataforma: 'PC',
    calificacion: 9,
    descripcion: 'Prueba',
    imagen: 'https://example.com/a.jpg',
  );

  test('Reabrir recupera nombre, favoritos y eliminación persistida', () async {
    String? disco;
    DatosLocalesService abrir(FavoritosService favoritos) =>
        DatosLocalesService(
          favoritos: favoritos,
          leer: () async => disco,
          escribir: (valor) async {
            disco = valor;
          },
        );
    final favoritos = FavoritosService();
    final primera = abrir(favoritos);
    await primera.iniciar();
    primera.cambiarNombre('  Daniel  ');
    favoritos.agregar(juego);
    await primera.guardadoPendiente;
    primera.dispose();
    favoritos.dispose();

    final restaurados = FavoritosService();
    final segunda = abrir(restaurados);
    await segunda.iniciar();
    expect(segunda.nombre, 'Daniel');
    expect(restaurados.favoritos.single.toJson(), juego.toJson());
    restaurados.eliminar(7);
    await segunda.guardadoPendiente;
    segunda.dispose();
    restaurados.dispose();
    final vacios = FavoritosService();
    final tercera = abrir(vacios);
    await tercera.iniciar();
    expect(vacios.favoritos, isEmpty);
    expect(tercera.nombre, 'Daniel');
    tercera.dispose();
    vacios.dispose();
  });

  test('Cambios rápidos guardan la última versión en orden', () async {
    String? disco;
    final favoritos = FavoritosService();
    final datos = DatosLocalesService(
      favoritos: favoritos,
      leer: () async => null,
      escribir: (valor) async {
        await Future<void>.delayed(const Duration(milliseconds: 1));
        disco = valor;
      },
    );
    await datos.iniciar();
    favoritos.agregar(juego);
    datos.cambiarNombre('Daniel');
    favoritos.eliminar(7);
    await datos.guardadoPendiente;
    expect(jsonDecode(disco!)['favoritos'], isEmpty);
    expect(jsonDecode(disco!)['nombre'], 'Daniel');
    datos.dispose();
    favoritos.dispose();
  });

  test('Error de escritura visible y reintento conserva cambios', () async {
    var falla = true;
    String? disco;
    final favoritos = FavoritosService();
    final datos = DatosLocalesService(
      favoritos: favoritos,
      leer: () async => null,
      escribir: (valor) async {
        if (falla) throw Exception('disco');
        disco = valor;
      },
    );
    await datos.iniciar();
    favoritos.agregar(juego);
    await datos.guardadoPendiente;
    expect(datos.error, isNotNull);
    expect(favoritos.favoritos, hasLength(1));
    falla = false;
    datos.reintentarGuardado();
    await datos.guardadoPendiente;
    expect(datos.error, isNull);
    expect(jsonDecode(disco!)['favoritos'], hasLength(1));
    datos.dispose();
    favoritos.dispose();
  });

  test(
    'Datos dañados no se sobrescriben ni se restauran parcialmente',
    () async {
      var escrituras = 0;
      final favoritos = FavoritosService();
      final datos = DatosLocalesService(
        favoritos: favoritos,
        leer: () async => '{"version":1,"nombre":"Daniel","favoritos":[{}]}',
        escribir: (_) async {
          escrituras++;
        },
      );
      await expectLater(datos.iniciar(), throwsA(isA<Error>()));
      expect(favoritos.favoritos, isEmpty);
      expect(datos.nombre, 'Jugador');
      expect(escrituras, 0);
      datos.dispose();
      favoritos.dispose();
    },
  );
  testWidgets('Perfil muestra el nombre y estadísticas recuperados', (
    tester,
  ) async {
    final favoritos = FavoritosService();
    final datos = DatosLocalesService(
      favoritos: favoritos,
      leer: () async => jsonEncode({
        'version': 1,
        'nombre': 'Daniel',
        'favoritos': [juego.toJson()],
      }),
      escribir: (_) async {},
    );
    await datos.iniciar();
    await tester.pumpWidget(
      MaterialApp(
        home: PerfilScreen(servicio: favoritos, datos: datos),
      ),
    );
    expect(find.text('Daniel'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    await tester.tap(find.text('Editar nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Alejandro');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    await datos.guardadoPendiente;
    expect(datos.nombre, 'Alejandro');
    await tester.pumpWidget(const SizedBox());
    datos.dispose();
    favoritos.dispose();
  });
}
