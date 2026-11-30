import 'package:flutter/material.dart';

import '../models/videojuego.dart';
import '../services/videojuego_service.dart';
import '../widgets/tarjeta_videojuego.dart';
import '../widgets/etiqueta_genero.dart';
import '../widgets/estado_vacio.dart';
import 'detalle_screen.dart';

class CatalogoScreen extends StatefulWidget {
  final VideojuegoService? servicio;
  const CatalogoScreen({super.key, this.servicio});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  late final VideojuegoService servicio =
      widget.servicio ?? VideojuegoService();
  final TextEditingController buscador = TextEditingController();
  late Future<List<Videojuego>> futuroVideojuegos;

  String textoBusqueda = '';
  String generoSeleccionado = 'Todos';

  @override
  void initState() {
    super.initState();
    futuroVideojuegos = servicio.cargarVideojuegos();
  }

  void recargar() => setState(() {
    futuroVideojuegos = servicio.cargarVideojuegos();
  });

  @override
  void dispose() {
    buscador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          IconButton(
            tooltip: 'Actualizar catálogo',
            onPressed: recargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Videojuego>>(
        future: futuroVideojuegos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Column(
              children: [
                const Expanded(
                  child: EstadoVacio(
                    icono: Icons.error_outline,
                    titulo: 'No fue posible cargar el catálogo',
                    descripcion: 'Comprueba la conexión y vuelve a intentarlo.',
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton.icon(
                      onPressed: recargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ),
                ),
              ],
            );
          }

          final juegos = snapshot.data ?? [];

          final generos = <String>[
            'Todos',
            ...juegos.map((juego) => juego.genero).toSet(),
          ];

          final generoActivo = generos.contains(generoSeleccionado)
              ? generoSeleccionado
              : 'Todos';
          final filtrados = juegos.where((juego) {
            final coincideNombre = juego.nombre.toLowerCase().contains(
              textoBusqueda.toLowerCase(),
            );

            final coincideGenero =
                generoActivo == 'Todos' || juego.genero == generoActivo;

            return coincideNombre && coincideGenero;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: buscador,
                  onChanged: (valor) {
                    setState(() {
                      textoBusqueda = valor;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar videojuego...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: textoBusqueda.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              buscador.clear();
                              setState(() => textoBusqueda = '');
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: generos.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final genero = generos[index];
                    final seleccionado = genero == generoActivo;

                    return ChoiceChip(
                      label: genero == 'Todos'
                          ? const Text('Todos')
                          : EtiquetaGenero(genero: genero),
                      selected: seleccionado,
                      onSelected: (valor) {
                        setState(() {
                          generoSeleccionado = genero;
                        });
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${filtrados.length} videojuegos encontrados',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Expanded(
                child: filtrados.isEmpty
                    ? const EstadoVacio(
                        icono: Icons.search_off,
                        titulo: 'No se encontraron videojuegos',
                        descripcion: 'Prueba otro nombre o cambia el género.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filtrados.length,
                        itemBuilder: (context, index) {
                          final juego = filtrados[index];

                          return TarjetaVideojuego(
                            videojuego: juego,
                            alPresionar: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DetalleScreen(videojuego: juego),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
