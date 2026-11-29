# Frames de GameZone listos para importar a Figma

Esta carpeta contiene el diseño de las **5 pantallas + flujo** construido con los
colores, textos y datos reales de la app. Los archivos son **SVG editable**:
al importarlos a Figma conservan formas, textos y capas (no son imágenes planas).

## Archivos

| Archivo | Frame en Figma | Contenido | Fuente de datos |
|---|---|---|---|
| `01-inicio.svg` | `01 Inicio` | Destacados y accesos rápidos | `GET /videojuegos` |
| `02-catalogo.svg` | `02 Catálogo` | Buscador, chips y lista | `GET /videojuegos` |
| `03-detalle.svg` | `03 Detalle` | Portada, calificación, plataformas, descripción | `GET /videojuegos/:id` |
| `04a-favoritos-vacio.svg` | `04a Favoritos vacío` | Estado vacío | Local (`FavoritosService`) |
| `04b-favoritos-con-items.svg` | `04b Favoritos con items` | Lista con corazones para quitar | Local (`FavoritosService`) |
| `05-perfil.svg` | `05 Perfil` | Avatar, nombre editable y estadísticas | Local / sesión |
| `00-flujo.svg` | `00 Flujo` | Mapa de navegación y endpoints | — |

> El mínimo de la consigna son 5 pantallas; aquí hay **6 frames de pantalla**
> (Favoritos tiene dos variantes) más el flujo.

## Vista previa sin Figma

En `preview/` hay un PNG por frame (`01-inicio.png`, `02-catalogo.png`, …),
generado a tamaño real (390 × 844; flujo 1400 × 760). Sirve para revisar el
diseño y adjuntarlo al reporte, pero **no sustituye** al archivo de Figma
publicado.

## Cómo llevarlos a Figma (5 minutos)

1. Abre tu archivo de Figma (o crea uno nuevo: **New design file**).
2. Menú **File → Import…** y selecciona los 7 `.svg` de esta carpeta.
   - También puedes arrastrarlos desde el explorador de Windows al canvas.
3. Figma crea un frame por archivo con el tamaño correcto:
   - Pantallas: **390 × 844** (iPhone 13/14).
   - Flujo: **1400 × 760**.
4. Renombra los frames con los nombres de la tabla y ordénalos así:
   `00 Flujo`, `01 Inicio`, `02 Catálogo`, `03 Detalle`,
   `04a Favoritos vacío`, `04b Favoritos con items`, `05 Perfil`.
5. Opcional: reemplaza las portadas de color por las imágenes reales de
   `api-mock/db.json` (campo `imagen`) para que coincidan con la app.
6. En **Prototype**, conecta:
   - Inicio → Catálogo (accesos y botón), Inicio/Catálogo/Favoritos → Detalle,
     Detalle → atrás, y la barra inferior entre las 4 secciones.
7. **Share → Copy link** con acceso de "Anyone with the link can view" y pega
   el enlace en `docs/reporte-final.md` (sección 2) y en `docs/FIGMA.md`.
8. Exporta cada frame como PNG (**Export → 1x**) y guárdalos en `docs/figma/`.
   Ese paso ya está hecho: las 5 capturas finales están en esa carpeta.

## Notas para la defensa

- Inicio y Catálogo consumen `GET /videojuegos`.
- Detalle consume `GET /videojuegos/:id`; si falla, conserva el objeto recibido.
- Favoritos y Perfil son estado local de sesión: **no** consumen HTTP.
- Los tokens de color y layout están documentados en [`../FIGMA.md`](../FIGMA.md).
- Estos SVG son una base editable: el archivo de Figma publicado es el entregable.
