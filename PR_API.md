# Integrar API REST mock, consumo HTTP en el catálogo y diseño Figma

Base: `main`. Comparar: `feature/api-videojuegos`.
Título sugerido: **Integrar API REST mock, consumo HTTP en el catálogo y diseño Figma**.

Esta rama completa la parte de API y diseño de la entrega del 30 de noviembre.
El catálogo deja de depender solo del JSON empaquetado: ahora consume una API
REST real (json-server) y mantiene el archivo local como respaldo.

## Cambios principales

- `api-mock/`: API REST con `json-server` sobre `db.json` (6 videojuegos).
  Endpoints `GET /videojuegos`, `GET /videojuegos/:id` y filtros `?genero=`, `?q=`.
- `package:http` agregado a `pubspec.yaml` y `pubspec.lock`.
- `VideojuegosApi`: cliente HTTP con timeout de 5 s, validación de estado y
  mapeo a `Videojuego` (inyectable para pruebas con `MockClient`).
- `VideojuegoService`: intenta la API primero y usa `assets/data/videojuegos.json`
  como respaldo; expone `ultimaFuente` (`api`/`local`).
- Consumo real por pantalla:
  - Inicio → `GET /videojuegos` (destacados).
  - Catálogo → `GET /videojuegos` (búsqueda y filtro sobre la respuesta).
  - Detalle → `GET /videojuegos/:id` (conserva el objeto recibido si falla).
- Documentación: `docs/API.md`, `docs/FIGMA.md`, `docs/reporte-final.md`
  (con nombres de la bina) y `README.md` actualizados.
- Diseño: 7 SVG editables en `docs/figma-import/` (5 pantallas, variante de
  Favoritos y flujo) más vistas PNG en `docs/figma-import/preview/`.

## Verificación

- `flutter pub get`: completado.
- `flutter analyze --no-pub`: sin incidencias.
- `flutter test --no-pub`: 18 pruebas aprobadas (12 anteriores + 6 de API).
- `flutter build web --release --no-pub`: compilación correcta.
- `dart run tools/probar_api.dart` contra `npm run start`: `GET /videojuegos`
  devuelve 6 juegos y `GET /videojuegos/1` devuelve Minecraft.

## Nota

Para probar en local: `cd api-mock && npm run start`, y en otra terminal
`flutter run -d chrome`. En emulador Android usar
`--dart-define=API_BASE_URL=http://10.0.2.2:3000`.

Los favoritos y el perfil siguen siendo estado local de sesión. Queda pendiente
publicar el archivo de Figma con el enlace final y exportar las capturas
definitivas. No fusionar automáticamente: revisar primero el equipo.
