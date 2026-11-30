<div align="center">

<img src="portada/pleca-gob.png" alt="Pleca institucional" width="560">

**TECNOLÓGICO NACIONAL DE MÉXICO**  
**INSTITUTO TECNOLÓGICO DE TLAXIACO**

<img src="portada/logo-tec.png" alt="Logo Instituto Tecnológico de Tlaxiaco" width="90">

**DESARROLLO DE APLICACIONES MÓVILES**

**“GameZone — Catálogo de videojuegos con API REST y diseño en Figma”**

PRESENTA:  
**LUIS ALEXIS MORALES JOSE**  
**DANIEL ALEJANDRO LOPEZ CAMARILLO**

DOCENTE:  
**Josué Israel Vásquez Martínez**

GRUPO: **7US**  
CARRERA: **ING. EN SISTEMAS COMPUTACIONALES**

Tlaxiaco, Oax., 30 de noviembre de 2026.

*“Educación, Ciencia y Tecnología, Progreso Día con Día”*

</div>

> Vista previa de la portada: [portada.png](portada/portada.png) · [Fuente HTML](portada/portada.html)

---

# Reporte final — GameZone

**Proyecto:** GameZone (catálogo de videojuegos)  
**Bina:** Luis Alexis Morales Jose — Daniel Alejandro Lopez Camarillo  
**Repositorio:** https://github.com/LuisAlexisMorales/gamezone  
**Rama de esta entrega:** `main` (PR #6 integrado)
**Fecha de entrega:** 30 de noviembre de 2026

**APK release (Android):** [GameZone-release.apk](../apk/GameZone-release.apk) ·
[Descarga directa desde GitHub](https://github.com/LuisAlexisMorales/gamezone/raw/main/apk/GameZone-release.apk) ·
SHA-256: `91974D4764D441599B208D4EE354C5A1F501335A21EB19AF7D557983BEEB3CEF`

> Instalación: descarga el APK y ábrelo en el Android (permitir instalar desde
> fuentes desconocidas), o ejecuta `adb install -r apk/GameZone-release.apk`.
> Para ver el consumo de la API, conecta el USB y ejecuta
> `.\tools\preparar_presentacion.ps1`; sin la API disponible el APK usa el
> respaldo local y el catálogo sigue funcionando. Instrucciones en
> [`apk/README.md`](../apk/README.md).

---

## 1. Problemática y objetivo

**Problemática.** Muchas personas que juegan en distintas plataformas no tienen un lugar simple para explorar videojuegos, revisar su información clave (género, plataformas, calificación, descripción) y guardar los que les interesan.

**Objetivo.** Desarrollar una aplicación móvil/web con Flutter que permita explorar un catálogo de videojuegos consumiendo una API, consultar el detalle de cada juego, administrar favoritos y visualizar un perfil básico, con un diseño previo en Figma y documentación del proceso.

**Usuarios.** Jugadores que quieren descubrir y organizar videojuegos de forma rápida.

---

## 2. Diseño en Figma (mínimo 5 pantallas)

> El diseño está publicado en Figma con el enlace de abajo. Los frames SVG de
> `docs/figma-import/` sirven como base editable y las capturas definitivas ya
> exportadas desde Figma están en `docs/figma/`.

- **Link Figma (Figma Make):** https://www.figma.com/make/OzjR4hEX8CiofjU180JBIg/Dise%C3%B1ar-pantallas-de-GameZone?code-node-id=0-6&p=f&t=qHc2c3uu0KYk79eP-0&fullscreen=1
- **Guía de diseño:** ver `docs/FIGMA.md` (tokens, layout por pantalla, notas de API).
- **Frames editables listos para importar:** `docs/figma-import/` (7 SVG: 5 pantallas, variante de Favoritos y flujo). Vistas PNG en `docs/figma-import/preview/`. Instrucciones en `docs/figma-import/LEEME.md`.
- **Capturas de la entrega base exportadas desde Figma:** `docs/figma/01-inicio.png`, `02-catalogo.png`, `03-detalle.png`, `04-favoritos.png` y `05-perfil.png`.

### Pantallas

| # | Pantalla | Descripción | Fuente de datos |
|---|---|---|---|
| 1 | Inicio | Bienvenida, destacados (3 juegos), accesos a Catálogo/Favoritos | `GET /videojuegos` |
| 2 | Catálogo | Búsqueda, filtro por género, lista de tarjetas, contador | `GET /videojuegos` |
| 3 | Detalle | Portada, nombre, género, calificación, plataformas, descripción, favorito | `GET /videojuegos/:id` |
| 4 | Favoritos | Lista de favoritos o estado vacío | Local persistente (`FavoritosService` y `DatosLocalesService`) |
| 5 | Perfil | Avatar, nombre editable, stats (favoritos, géneros únicos) | Local persistente |

### Flujo de navegación

- Barra inferior (`IndexedStack`): Inicio ↔ Catálogo ↔ Favoritos ↔ Perfil (conserva estado). Nombre y favoritos se recuperan al volver a abrir la aplicación.
- Inicio/Catálogo/Favoritos → Detalle (tap en tarjeta, `Navigator.push`).
- Detalle → volver (`Navigator.pop`).
- Inicio tiene accesos directos a Favoritos y Catálogo en el AppBar.

### Flujo de la app (captura)

![Flujo real de la app: pantallas, navegación y endpoints](capturas/08-flujo-app.png)

> El diagrama muestra las 5 pantallas ejecutadas, las tres que consumen HTTP y
> las dos que usan estado local. Detalle se abre por encima (`Navigator.push`)
> y la barra inferior usa `IndexedStack`, por eso no se pierde la búsqueda ni
> el nombre al cambiar de sección.

---

## 3. Arquitectura y cómo funciona

### Diagrama simple

```text
Flutter App (lib/)
  ├─ Pantallas: Inicio / Catálogo / Detalle / Favoritos / Perfil
  ├─ Servicios:  VideojuegoService  ──HTTP──▶  json-server (api-mock/db.json)
  │                                      └──fallback──▶ assets/data/videojuegos.json
  └─ Estado:     FavoritosService (ChangeNotifier + almacenamiento local)
```

### Flujo técnico (ejemplo)

1. El usuario abre **Catálogo**.
2. `CatalogoScreen` llama a `VideojuegoService.cargarVideojuegos()`.
3. El servicio intenta `GET http://localhost:3000/videojuegos` vía `VideojuegosApi` (`package:http`).
4. Si responde 200, decodifica JSON → `List<Videojuego>` y la pantalla muestra las tarjetas.
5. Si la API falla/timeout (5 s), el servicio carga `assets/data/videojuegos.json` con `rootBundle` (respaldo).
6. La pantalla maneja estados: **loading** (spinner), **error** (EstadoVacio), **vacío** (sin resultados de búsqueda/filtro), **datos** (lista).

### API mock

- Carpeta: `api-mock/` (Node + `json-server`).
- Datos: `api-mock/db.json` (misma información que el JSON local, envuelta en `{ "videojuegos": [...] }`).
- Levantar: `cd api-mock && npm install && npm run start` → `http://localhost:3000`
  (el script escucha en `0.0.0.0` para dispositivos Android).
- Para la presentación con cable USB:
  `.\tools\preparar_presentacion.ps1` levanta la API, hace
  `adb reverse tcp:3000 tcp:3000` y ejecuta GameZone en el dispositivo conectado.

### Cómo funciona el endpoint y cómo se conecta con la app

**1. El servidor.** `json-server` lee `api-mock/db.json`, donde está la clave
`"videojuegos"` con los 6 objetos. Al iniciarlo expone automáticamente rutas
REST: `GET /videojuegos` devuelve el arreglo completo y `GET /videojuegos/1`
devuelve solo Minecraft. No hay base de datos ni autenticación: es una API mock.

**2. Lo que responde el endpoint.** La app recibe exactamente este JSON (el
mismo que se ve en el navegador):

```json
{
  "id": 1,
  "nombre": "Minecraft",
  "genero": "Sandbox",
  "plataforma": "PC, Consolas, Móvil",
  "calificacion": 9.0,
  "descripcion": "Explora mundos, construye estructuras y sobrevive utilizando tu creatividad.",
  "imagen": "https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2399830/header.jpg"
}
```

![Respuesta de GET /videojuegos en el navegador](capturas/06-endpoint-lista.png)

![Respuesta de GET /videojuegos/1 en el navegador](capturas/07-endpoint-detalle.png)

**3. El cliente en Flutter.** `lib/services/videojuegos_api.dart` usa
`package:http`, arma la URL con la base `http://localhost:3000`, aplica un
timeout de 5 segundos, valida el código 200, decodifica el JSON y lo convierte
en objetos `Videojuego` con `Videojuego.fromJson`:

```dart
final respuesta = await _cliente
    .get(Uri.parse('$_baseUrl/videojuegos'))
    .timeout(_tiempoLimite);

if (respuesta.statusCode != 200) {
  throw Exception('Error HTTP ${respuesta.statusCode} al cargar el catálogo');
}

final List<dynamic> datos = jsonDecode(respuesta.body) as List<dynamic>;
return datos
    .map((dato) => Videojuego.fromJson(dato as Map<String, dynamic>))
    .toList();
```

**4. La conexión pantalla ↔ endpoint.** `VideojuegoService` es el intermediario:

| Pantalla | Llama a | Cuándo | Qué hace con la respuesta |
|---|---|---|---|
| Inicio | `GET /videojuegos` | `FutureBuilder` al construir | Toma los 3 primeros como destacados |
| Catálogo | `GET /videojuegos` | `initState` | Llena la lista y aplica búsqueda/filtro |
| Detalle | `GET /videojuegos/:id` | `initState` al abrir la tarjeta | Actualiza portada, género, calificación, plataformas y descripción |

Si el servidor no responde, el servicio carga `assets/data/videojuegos.json`
con `rootBundle` y expone `ultimaFuente` (`api` o `local`). En Detalle, si la
petición falla, conserva el objeto que ya traía desde la lista. Así la app
sigue funcionando aunque la API esté apagada.

**5. URL base por plataforma.** Por defecto es `http://localhost:3000`. Para
emulador Android se compila con
`--dart-define=API_BASE_URL=http://10.0.2.2:3000`; en un dispositivo físico,
con la IP de la PC. Ver `docs/API.md` para el detalle.

### Evidencia de la app corriendo

Estas capturas corresponden a la entrega base con Flutter Web y la API levantada; no son capturas nuevas de los controles de recarga ni de persistencia. En Detalle se
tocó el corazón para guardar Minecraft; por eso Favoritos muestra 1 juego y
Perfil muestra 1 favorito y 1 género (flujo real de extremo a extremo).

![Inicio con destacados desde la API](capturas/01-inicio-app.png)

![Catálogo con los 6 juegos de la API](capturas/02-catalogo-app.png)

![Detalle de Minecraft desde GET /videojuegos/1](capturas/03-detalle-app.png)

![Favoritos con Minecraft guardado desde Detalle](capturas/04-favoritos-app.png)

![Perfil con estadísticas actualizadas](capturas/05-perfil-app.png)

![App ejecutándose en el dispositivo Android conectado](capturas/09-dispositivo-android.png)

---

## 4. Qué se ocupó

| Herramienta | Uso |
|---|---|
| Flutter / Dart | Desarrollo de la app (SDK ^3.12.0, Dart 3.x) |
| Figma | Diseño de las 5 pantallas y flujo publicado con enlace compartible |
| VS Code / Android Studio | Edición y ejecución |
| Node.js + npm | Ejecutar la API mock |
| json-server | Servidor REST mock para el catálogo |
| Git + GitHub | Control de versiones, ramas, PRs, commits |
| PowerShell | Comandos en Windows |

---

## 5. Pasos realizados

1. **Definición:** problemática (catálogo de videojuegos) y alcance MVP.
2. **Modelo y datos:** `Videojuego` + `assets/data/videojuegos.json`.
3. **UI base:** Inicio, Catálogo, Detalle, tarjetas, tema Material 3.
4. **Favoritos:** `FavoritosService` (ChangeNotifier), pantalla, widgets y pruebas (PR #2).
5. **Perfil y navegación:** Perfil, `NavegacionScreen` con `IndexedStack`, widgets y pruebas (PR #3).
6. **API REST:** `api-mock/` con json-server; `VideojuegosApi` (http) + respaldo local; consumo en Inicio, Catálogo y Detalle; pruebas (`feature/api-videojuegos`).
7. **Diseño:** guía Figma y capturas finales (`docs/FIGMA.md`, `docs/figma/`); evidencia de ejecución y endpoints en `docs/capturas/`.
8. **Documentación:** README, `docs/API.md`, reporte final.

---

## 6. Librerías y dónde entran

| Librería | Versión (pubspec) | Uso | Dónde se usa |
|---|---:|---|---|
| `flutter` (SDK) | sdk | Framework UI | todo `lib/` |
| `cupertino_icons` | ^1.0.8 | Iconos estilo iOS | disponible para widgets |
| `http` | ^1.2.0 | Peticiones HTTP a la API | `lib/services/videojuegos_api.dart` |
| `flutter_test` (dev) | sdk | Pruebas unitarias/widget | `test/*.dart` |
| `flutter_lints` (dev) | ^6.0.0 | Reglas de análisis estático | `analysis_options.yaml` |
| `json-server` (Node, dev) | ^0.17.4 | API REST mock | `api-mock/package.json` |

---

## 7. Códigos relevantes

### 7.1 Modelo (`lib/models/videojuego.dart`)
```dart
factory Videojuego.fromJson(Map<String, dynamic> json) {
  return Videojuego(
    id: json['id'] as int,
    nombre: json['nombre'] as String,
    genero: json['genero'] as String,
    plataforma: json['plataforma'] as String,
    calificacion: (json['calificacion'] as num).toDouble(),
    descripcion: json['descripcion'] as String,
    imagen: json['imagen'] as String,
  );
}
```

### 7.2 Cliente HTTP (`lib/services/videojuegos_api.dart`)
```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

Future<List<Videojuego>> fetchVideojuegos() async {
  final respuesta = await _cliente
      .get(Uri.parse('$baseUrl/videojuegos'))
      .timeout(const Duration(seconds: 5));
  if (respuesta.statusCode != 200) {
    throw Exception('Error HTTP ${respuesta.statusCode}');
  }
  final List<dynamic> datos = jsonDecode(respuesta.body) as List<dynamic>;
  return datos.map((d) => Videojuego.fromJson(d as Map<String, dynamic>)).toList();
}
```

### 7.3 Servicio con respaldo (`lib/services/videojuego_service.dart`)
```dart
Future<List<Videojuego>> cargarVideojuegos() async {
  try {
    final juegos = await _api.fetchVideojuegos(); // GET /videojuegos
    ultimaFuente = 'api';
    return juegos;
  } catch (_) {
    ultimaFuente = 'local';
    return _cargarLocal(); // assets/data/videojuegos.json
  }
}
```

### 7.4 Consumo en pantalla (patrón, `CatalogoScreen`)
```dart
late Future<List<Videojuego>> futuroVideojuegos;

@override
void initState() {
  super.initState();
  futuroVideojuegos = servicio.cargarVideojuegos(); // GET /videojuegos
}
// En build: FutureBuilder -> loading / error (EstadoVacio) / lista filtrada
```

### 7.5 Detalle consume por id (`DetalleScreen`)
```dart
Future<void> _actualizarDesdeApi() async {
  final actualizado = await _servicio.cargarVideojuegoPorId(
    _videojuego.id, respaldo: _videojuego); // GET /videojuegos/:id
  if (!mounted) return;
  setState(() => _videojuego = actualizado);
}
```

---

## 8. Pantallas donde se consume un endpoint

| Pantalla | Archivo | Endpoint | Cuándo se llama | Qué hace con la respuesta | Manejo error/vacío |
|---|---|---|---|---|---|
| Inicio | `lib/screens/inicio_screen.dart` | `GET /videojuegos` | Al construir (`FutureBuilder`/servicio) | Muestra 3 destacados y accesos | Loader; si falla, respaldo local; mensaje si vacío |
| Catálogo | `lib/screens/catalogo_screen.dart` | `GET /videojuegos` | `initState` → `cargarVideojuegos()` | Llena lista; búsqueda y filtro por género sobre la respuesta | Loader, `EstadoVacio` en error, `EstadoVacio` sin resultados |
| Detalle | `lib/screens/detalle_screen.dart` | `GET /videojuegos/:id` | `initState` → `_actualizarDesdeApi()` | Actualiza portada, nombre, género, calificación, plataformas, descripción | Si falla, conserva el objeto recibido desde la lista |

**No consumen endpoint HTTP:** Favoritos (`FavoritosService` y almacenamiento local) y Perfil (almacenamiento local).

**Prueba manual rápida:**
```powershell
cd api-mock; npm install; npm run start   # terminal 1
# terminal 2, en la raíz del repo:
flutter run -d chrome
# verificar endpoints en navegador: http://localhost:3000/videojuegos
dart run tools/probar_api.dart             # prueba CLI del consumo real
```

---

## 9. Repositorio GitHub y commits

- **Repo:** https://github.com/LuisAlexisMorales/gamezone
- **Ramas relevantes:** `main`, `feature/favoritos`, `feature/perfil-navegacion`, `feature/api-videojuegos`.
- **PRs fusionados:** #1 modelo, #2 favoritos, #3 perfil/navegación, #4 API (primera entrega) , #5 API + diseño Figma (merge en `8e150cc`) y #6 persistencia local (merge en `ef8bdea`). Borrador del PR #5 en `PR_API.md`.

### Commits destacados (recientes)

| Commit | Mensaje | Aporte |
|---|---|---|
| `8e150cc` | `Merge pull request #5 from LuisAlexisMorales/feature/api-videojuegos` | Entrega final integrada en `main` |
| `8fc0536` | `feat(api): agregar API REST mock con json-server...` | `api-mock/db.json`, `package.json`, lock |
| `daf8e6b` | `feat(app): consumir GET /videojuegos y GET /videojuegos/:id...` | `VideojuegosApi`, http, servicio con fallback, Detalle por id, tests |
| `7f5876a` | `docs: documentar la API, endpoints por pantalla...` | README, `docs/API.md` |
| `89e4766` | `Completar perfil y navegación...` | Perfil, navegación, widgets, pruebas |
| `4d85096` | `Implementar favoritos compartidos...` | FavoritosService, pantalla, widgets |

> Ejecuta `git log --oneline --graph -n 15` para la vista actualizada.

---

## 10. Pruebas y verificación

Validación automatizada de la versión actualizada:

```powershell
flutter pub get
flutter analyze --no-pub   # No issues found
flutter test --no-pub      # 25 tests passed (18 de la base + 5 de persistencia + 2 de recarga)
flutter build web --release --no-pub  # Built build\web
dart run tools/probar_api.dart        # GET /videojuegos -> 6; GET /videojuegos/1 OK
```

Las pruebas de API (`test/api_test.dart`) usan `MockClient` de `package:http/testing.dart` para simular respuestas HTTP y validar parseo, errores y fallback local.

---

## 11. Conclusiones y mejoras futuras

**Conclusiones.** GameZone cumple el flujo base de una app de catálogo: diseño (guía + referencia), navegación por 5 pantallas, consumo real de endpoints REST (`GET /videojuegos`, `GET /videojuegos/:id`), manejo de loading/error/vacío, favoritos persistentes en el dispositivo y documentación con commits.

**Mejoras futuras.**
- Sincronizar favoritos entre dispositivos mediante un servicio con cuentas de usuario.
- Autenticación y favoritos por usuario.
- Paginación/búsqueda en servidor (`json-server` ya soporta `?q=` y `_page`).
- Deploy de la API mock a un servicio público para que la app funcione sin localhost.
- Pruebas de integración end-to-end con la app corriendo contra json-server.

---

## Anexos / pendientes para cerrar entrega

- [x] Aplicar la **portada institucional** (imágenes y datos en `docs/portada/`).
- [x] Pegar **link de Figma** en la sección 2.
- [x] Preparar los **frames editables** para Figma en `docs/figma-import/`.
- [x] Publicar el archivo de Figma y compartir el enlace (sección 2).
- [x] Completar nombres de la **bina** en portada.
- [x] Exportar capturas Figma finales a `docs/figma/` (5 PNG actualizados).
- [x] Crear y fusionar el PR de `feature/api-videojuegos` → `main` (PR #5, merge `8e150cc`).
- [ ] Revisar que el repo sea accesible para el docente.
- [x] Agregar capturas de la app corriendo, de los endpoints y del flujo (`docs/capturas/`).
- [x] Incluir el APK release en `apk/` y enlazarlo en el reporte.


## 12. Mejoras integradas y aportación del integrante 2

El PR #6 de al3-dan se integró en main con el merge ef8bdea. Conserva nombre y favoritos entre reinicios mediante shared_preferences. La recuperación ocurre antes de mostrar las pantallas; las estadísticas usan los favoritos restaurados. Las escrituras se procesan en orden y el usuario puede reintentar un guardado fallido. Los datos permanecen en el mismo dispositivo; en web se requiere el mismo navegador y origen, incluido el puerto.

También se añadieron Actualizar destacados en Inicio, Actualizar catálogo, Reintentar ante fallos de carga y Limpiar búsqueda. Detalle usa Volver para regresar a su pantalla de origen. Inicio conserva su solicitud mientras se reconstruye la interfaz, evitando cargas repetidas innecesarias. Android declara el permiso de Internet en el manifiesto principal; la API HTTP de desarrollo debe probarse con la configuración de red de la plataforma y no equivale a un servicio público HTTPS.

Estas mejoras se prepararon con asistencia de Codex y commits con la identidad Git configurada de al3-dan. No sustituyen la revisión entre compañeros ni demuestran por sí solas la actividad conjunta de conflictos.

### Correspondencia con Figma

Figma Make es un prototipo independiente de Flutter. Su guardado usa localStorage; Flutter usa shared_preferences. El diseño incorpora el mensaje de guardado y un panel externo para los estados de demostración, marcados como simulaciones. Las pantallas principales conservan Inicio, Catálogo, Detalle, Favoritos y Perfil.

La publicación en Comunidad devolvió un error de permisos y no se confirmó la publicación de la última versión. El enlace editable del proyecto conserva los cambios; el propietario debe verificar el acceso del docente y la publicación si forma parte de la entrega.

### Verificación y pendientes reales

- 25 pruebas automatizadas aprobadas, análisis sin incidencias y compilación web release correcta.
- Las pruebas de persistencia recrean el servicio con almacenamiento simulado; no equivalen a una prueba manual observada en un dispositivo físico.
- La bina debe registrar el resultado manual de guardar nombre y favoritos, cerrar y abrir, y comprobar una eliminación persistida, con capturas reales.
- Los cinco conflictos descritos en CONFLICTOS_GIT.md siguen siendo ejercicios automáticos de práctica; falta la evidencia de participación conjunta si la rúbrica la exige.
- Revisar acceso del docente al repositorio y a Figma, actualizar capturas y preparar la defensa técnica.
