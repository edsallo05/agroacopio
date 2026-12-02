import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'viewmodels/session_viewmodel.dart';
import 'viewmodels/tema_viewmodel.dart';
import 'views/login_view.dart';
import 'views/main_shell.dart';

void main() {
  // Diagnóstico: si un widget falla al construirse, muestra el error en pantalla.
  ErrorWidget.builder = (details) => Material(
        color: const Color(0xFFFEF2F2),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Text(
            'ERROR EN PANTALLA:\n${details.exceptionAsString()}\n\n${details.stack}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF991B1B)),
          ),
        ),
      );
  runApp(const ProviderScope(child: AgroAcopioApp()));
}

class AgroAcopioApp extends ConsumerStatefulWidget {
  const AgroAcopioApp({super.key});

  @override
  ConsumerState<AgroAcopioApp> createState() => _AgroAcopioAppState();
}

class _AgroAcopioAppState extends ConsumerState<AgroAcopioApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Cuando cambia el tema del teléfono, la app se reconstruye al instante.
  @override
  void didChangePlatformBrightness() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sesion = ref.watch(sessionProvider);
    final modo = ref.watch(temaProvider);
    final brillo = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final oscuro = modo == ThemeMode.dark || (modo == ThemeMode.system && brillo == Brightness.dark);
    // Los colores se leen al construir cada widget: hay que fijarlos antes de armar la app.
    AppColors.oscuro = oscuro;

    return MaterialApp(
      // Cambiar la clave reconstruye toda la app con el nuevo tema.
      key: ValueKey('tema-$oscuro'),
      title: 'AgroAcopio Productores',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.construir(oscuro),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: sesion.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, __) => const LoginView(),
        data: (s) => s.estaIdentificado ? const MainShell() : const LoginView(),
      ),
    );
  }
}
