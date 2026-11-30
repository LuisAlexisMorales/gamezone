# Persistencia local de favoritos y perfil

Contribución preparada en `feature/persistencia-favoritos-perfil` con la identidad
Git configurada de `al3-dan`, con asistencia de Codex. Integrado en main mediante el PR #6 (ef8bdea), por solicitud del usuario. La revisión conjunta sigue siendo evidencia separada.

## Cambio visible
Antes, cerrar la aplicación borraba favoritos y nombre. Ahora se recuperan al
iniciar en el mismo dispositivo (en web, mismo navegador y origen/puerto).
Las estadísticas se calculan sobre los favoritos recuperados.

## Implementación
- `DatosLocalesService` guarda un JSON versionado con nombre y juegos completos.
- `shared_preferences` mediante `SharedPreferencesAsync` usa almacenamiento local.
- El inicio espera la recuperación antes de mostrar las pantallas.
- Las escrituras se procesan en orden para conservar el último cambio.
- Un fallo de escritura muestra un aviso con Reintentar. Un fallo de lectura o
  datos inválidos ofrece reintentar y evita sobrescribir la información existente.
- No hay cuentas, sincronización entre dispositivos ni cifrado. Borrar datos de
  la aplicación/navegador elimina lo guardado. No se destina a datos críticos.

## Validación y evidencia manual de la bina
Las pruebas automatizadas cubren reapertura simulada del servicio, eliminación,
cambios rápidos, fallo/reintento, datos dañados y Perfil con datos recuperados.

Para registrar evidencia real (pendiente de ejecutar y capturar por la bina):
1. Abrir la app y guardar dos juegos en Favoritos.
2. Editar el nombre en Perfil y comprobar las estadísticas.
3. Cerrar y abrir la app; en web mantener el mismo origen y puerto.
4. Comprobar nombre, juegos y estadísticas recuperados.
5. Quitar un juego, reiniciar y comprobar que sigue eliminado.
6. Adjuntar capturas y resultados al PR y pedir revisión al compañero.

Este PR no sustituye la actividad conjunta de cinco conflictos de la rúbrica.
Figma Make ya refleja la persistencia local y sus simulaciones se muestran en un panel separado. Las capturas históricas y la versión pública pueden seguir mostrando la entrega base.

## Resultado de esta implementación
- `flutter analyze --no-pub`: sin incidencias.
- `flutter test --no-pub`: 23 pruebas aprobadas (18 previas y 5 nuevas).
- `flutter build web --release --no-pub`: compilación correcta.
- No se ejecutó validación manual en navegador ni compilación Android.
- En este Windows, la preparación de enlaces de plugins avisó que requiere
  Modo de desarrollador para ejecución de escritorio; no impidió las pruebas
  ni la compilación web anteriores.
