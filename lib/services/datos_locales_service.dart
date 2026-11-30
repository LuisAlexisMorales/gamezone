import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/videojuego.dart';
import 'favoritos_service.dart';

/// Guarda una instantánea versionada y serializa las escrituras rápidas.
class DatosLocalesService extends ChangeNotifier {
  DatosLocalesService({
    required this.favoritos,
    required this.leer,
    required this.escribir,
  });
  static final instancia = DatosLocalesService(
    favoritos: FavoritosService.instancia,
    leer: () => SharedPreferencesAsync().getString(clave),
    escribir: (valor) => SharedPreferencesAsync().setString(clave, valor),
  );
  static const clave = 'gamezone.datos.v1';
  final FavoritosService favoritos;
  final Future<String?> Function() leer;
  final Future<void> Function(String) escribir;
  String nombre = 'Jugador';
  String? error;
  bool _iniciado = false;
  Future<void> _pendiente = Future.value();
  Future<void> get guardadoPendiente => _pendiente;

  Future<void> iniciar() async {
    if (_iniciado) return;
    final contenido = await leer();
    if (contenido != null) {
      // Validar todo antes de modificar el estado; no sobrescribir datos dañados.
      final datos = jsonDecode(contenido) as Map<String, dynamic>;
      if (datos['version'] != 1) {
        throw const FormatException('Versión desconocida');
      }
      final recuperado = datos['nombre'] as String;
      if (recuperado.trim().isEmpty || recuperado.characters.length > 40) {
        throw const FormatException('Nombre inválido');
      }
      final juegos = (datos['favoritos'] as List<dynamic>)
          .map((dato) => Videojuego.fromJson(dato as Map<String, dynamic>))
          .toList();
      nombre = recuperado;
      for (final juego in juegos) {
        favoritos.agregar(juego);
      }
    }
    _iniciado = true;
    favoritos.addListener(_guardar);
    notifyListeners();
  }

  void cambiarNombre(String valor) {
    final limpio = valor.trim();
    if (limpio.isEmpty || limpio.characters.length > 40) {
      throw ArgumentError('El nombre debe tener entre 1 y 40 caracteres');
    }
    if (nombre == limpio) return;
    nombre = limpio;
    _guardar();
    notifyListeners();
  }

  void reintentarGuardado() => _guardar();

  void _guardar() {
    final contenido = jsonEncode({
      'version': 1,
      'nombre': nombre,
      'favoritos': favoritos.favoritos.map((juego) => juego.toJson()).toList(),
    });
    _pendiente = _pendiente.then((_) async {
      try {
        await escribir(contenido);
        error = null;
      } catch (_) {
        error =
            'No se pudieron guardar los cambios. Reintenta antes de cerrar la app.';
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    favoritos.removeListener(_guardar);
    super.dispose();
  }
}
