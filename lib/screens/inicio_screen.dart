import 'package:flutter/material.dart';

import '../models/videojuego.dart';
import '../services/videojuego_service.dart';
import '../widgets/tarjeta_videojuego.dart';
import '../widgets/encabezado_seccion.dart';
import 'catalogo_screen.dart';
import 'detalle_screen.dart';
import 'favoritos_screen.dart';

class InicioScreen extends StatefulWidget {
  final VoidCallback? alAbrirCatalogo;
  final VoidCallback? alAbrirFavoritos;

  final VideojuegoService? servicio;
  const InicioScreen({
    super.key,
    this.alAbrirCatalogo,
    this.alAbrirFavoritos,
    this.servicio,
  });
  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late final VideojuegoService servicio =
      widget.servicio ?? VideojuegoService();
  late Future<List<Videojuego>> carga = servicio.cargarVideojuegos();
  void recargar() => setState(() {
    carga = servicio.cargarVideojuegos();
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GameZone'),
        actions: [
          IconButton(
            tooltip: 'Actualizar destacados',
            onPressed: recargar,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Abrir favoritos',
            icon: const Icon(Icons.favorite),
            onPressed:
                widget.alAbrirFavoritos ??
                () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const FavoritosScreen(),
                  ),
                ),
          ),
          IconButton(
            tooltip: 'Abrir catálogo',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed:
                widget.alAbrirCatalogo ??
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CatalogoScreen(),
                    ),
                  );
                },
          ),
        ],
      ),
      body: FutureBuilder<List<Videojuego>>(
        future: carga,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No fue posible cargar el catálogo.'),
                  FilledButton(
                    onPressed: recargar,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final juegos = snapshot.data ?? [];

          if (juegos.isEmpty) {
            return const Center(child: Text('No hay videojuegos disponibles.'));
          }

          final destacados = juegos.take(3).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Descubre tu próximo juego',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explora aventuras, mundos y nuevas experiencias.',
                style: TextStyle(color: Colors.black54, fontSize: 15),
              ),
              const SizedBox(height: 24),
              EncabezadoSeccion(
                titulo: 'Juegos destacados',
                accion: 'Ver catálogo',
                alPresionar:
                    widget.alAbrirCatalogo ??
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CatalogoScreen(),
                        ),
                      );
                    },
              ),
              const SizedBox(height: 12),
              for (final Videojuego juego in destacados)
                TarjetaVideojuego(
                  videojuego: juego,
                  alPresionar: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetalleScreen(videojuego: juego),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    widget.alAbrirCatalogo ??
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CatalogoScreen(),
                        ),
                      );
                    },
                icon: const Icon(Icons.explore),
                label: const Text('Explorar todos los juegos'),
              ),
            ],
          );
        },
      ),
    );
  }
}
