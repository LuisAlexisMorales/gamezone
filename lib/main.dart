import 'package:flutter/material.dart';
import 'services/datos_locales_service.dart';
import 'screens/navegacion_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InicioPersistente());
}

class GameZoneApp extends StatelessWidget {
  const GameZoneApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GameZone',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.obtenerTema(),
    home: const NavegacionScreen(),
    builder: (context, child) => ListenableBuilder(
      listenable: DatosLocalesService.instancia,
      builder: (context, _) => Column(
        children: [
          if (DatosLocalesService.instancia.error != null)
            Material(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(DatosLocalesService.instancia.error!),
                      ),
                      TextButton(
                        onPressed:
                            DatosLocalesService.instancia.reintentarGuardado,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(child: child!),
        ],
      ),
    ),
  );
}

class InicioPersistente extends StatefulWidget {
  const InicioPersistente({super.key});
  @override
  State<InicioPersistente> createState() => _InicioPersistenteState();
}

class _InicioPersistenteState extends State<InicioPersistente> {
  late Future<void> carga = DatosLocalesService.instancia.iniciar();
  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: carga,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const MaterialApp(
          home: Scaffold(body: Center(child: CircularProgressIndicator())),
        );
      }
      if (snapshot.hasError) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudieron recuperar tus datos guardados.'),
                  FilledButton(
                    onPressed: () => setState(() {
                      carga = DatosLocalesService.instancia.iniciar();
                    }),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return const GameZoneApp();
    },
  );
}
