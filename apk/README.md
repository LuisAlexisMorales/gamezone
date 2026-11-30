# APK de GameZone

Archivo: **`GameZone-release.apk`** (release, 49.5 MB).

- Compilado el 30 de noviembre de 2026 desde `main`, después de integrar el PR #6
  (persistencia de nombre y favoritos con `shared_preferences`).
- Paquete: `com.example.gamezone`.
- SHA-256: `91974D4764D441599B208D4EE354C5A1F501335A21EB19AF7D557983BEEB3CEF`
- Enlace en el reporte: [`docs/reporte-final.md`](../docs/reporte-final.md).

## Instalar

Desde la PC con el celular conectado:

```powershell
adb install -r apk/GameZone-release.apk
```

También puedes descargar el APK al teléfono y abrirlo, habilitando
**Instalar aplicaciones desconocidas**.

## Ejecutar con API

El APK viene con la URL base por defecto `http://localhost:3000`. Para que
consuma los endpoints reales en el dispositivo:

```powershell
cd C:\Desarrollo\gamezone
.\tools\preparar_presentacion.ps1
```

Eso levanta la API, hace `adb reverse tcp:3000 tcp:3000` y abre la app.
Si la API no está disponible, la app usa `assets/data/videojuegos.json`
como respaldo: el catálogo, favoritos y perfil siguen funcionando.

## Recompilar

```powershell
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk apk\GameZone-release.apk -Force
```
