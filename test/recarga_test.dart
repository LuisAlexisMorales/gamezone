import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamezone/models/videojuego.dart';
import 'package:gamezone/screens/catalogo_screen.dart';
import 'package:gamezone/screens/inicio_screen.dart';
import 'package:gamezone/services/videojuego_service.dart';

class ServicioPrueba extends VideojuegoService {
  int llamadas = 0;
  bool falla = true;
  @override
  Future<List<Videojuego>> cargarVideojuegos() async {
    llamadas++;
    if (falla) throw Exception('sin conexión');
    return [
      Videojuego(
        id: 1,
        nombre: 'Juego de prueba',
        genero: 'RPG',
        plataforma: 'PC',
        calificacion: 9,
        descripcion: 'Descripción',
        imagen: 'https://example.com/imagen.jpg',
      ),
    ];
  }
}

void main() {
  testWidgets(
    'Catálogo recupera error y permite limpiar y actualizar búsqueda',
    (tester) async {
      final servicio = ServicioPrueba();
      await tester.pumpWidget(
        MaterialApp(home: CatalogoScreen(servicio: servicio)),
      );
      await tester.pumpAndSettle();
      expect(find.text('No fue posible cargar el catálogo'), findsOneWidget);
      servicio.falla = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Juego de prueba'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'inexistente');
      await tester.pumpAndSettle();
      expect(find.text('No se encontraron videojuegos'), findsOneWidget);
      await tester.tap(find.byTooltip('Limpiar búsqueda'));
      await tester.pumpAndSettle();
      expect(find.text('Juego de prueba'), findsOneWidget);
      await tester.tap(find.byTooltip('Actualizar catálogo'));
      await tester.pumpAndSettle();
      expect(servicio.llamadas, 3);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Inicio reintenta después de error sin reconstruir la app', (
    tester,
  ) async {
    final servicio = ServicioPrueba();
    await tester.pumpWidget(
      MaterialApp(home: InicioScreen(servicio: servicio)),
    );
    await tester.pumpAndSettle();
    expect(servicio.llamadas, 1);
    servicio.falla = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Juego de prueba'), findsOneWidget);
    await tester.tap(find.byTooltip('Actualizar destacados'));
    await tester.pumpAndSettle();
    expect(servicio.llamadas, 3);
    expect(tester.takeException(), isNull);
  });
}
