import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../core/format.dart';
import '../data/providers.dart';
import '../domain/models.dart';
import '../viewmodels/account_viewmodel.dart';
import '../viewmodels/lots_viewmodel.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/productor_viewmodel.dart';
import '../viewmodels/session_viewmodel.dart';
import '../viewmodels/tema_viewmodel.dart';
import 'widgets/common.dart';

void abrirConfiguracion(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsView()));

/// Pantalla 7: URL del servidor y, si hay sesión, cierre de sesión.
/// Se puede abrir desde el ingreso, sin estar identificado.
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  late final TextEditingController _url = TextEditingController(
    text: ref.read(sessionProvider).valueOrNull?.servidorUrl ?? AppConfig.defaultServerUrl,
  );

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final url = _url.text.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La URL debe empezar con http:// o https://')),
      );
      return;
    }
    await ref.read(sessionProvider.notifier).guardarServidor(url);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('URL guardada.')));
  }

  Future<void> _cerrarSesion() async {
    final ok = await confirmar(
      context,
      titulo: '¿Cerrar sesión?',
      mensaje: 'Tendrás que escribir tu código de productor otra vez.',
      textoAfirmar: 'Sí, cerrar',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
    await ref.read(sessionProvider.notifier).cerrarSesion();
  }

  @override
  Widget build(BuildContext context) {
    final sesion = ref.watch(sessionProvider).valueOrNull;
    final identificado = sesion?.estaIdentificado ?? false;
    final nombre = ref.watch(nombreProductorProvider).valueOrNull;
    final encabezadoNombre = nombre == null ? '' : '$nombre\n';
    final lotes = ref.watch(lotsProvider.select((s) => s.lotes));
    final pagos = ref.watch(accountProvider).valueOrNull?.pagos ?? <Pago>[];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            EncabezadoSubpagina(titulo: Text('Configuración', style: AppText.headlineMd)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Column(
                  children: [
                    const _EstadoServidor(),
                    const SizedBox(height: 16),
                    TarjetaBlanca(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Tema', style: AppText.titleMd),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('Sistema')),
                          ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
                        ],
                        selected: {ref.watch(temaProvider)},
                        onSelectionChanged: (s) => ref.read(temaProvider.notifier).cambiar(s.first),
                      ),
                    ])),
                    const SizedBox(height: 16),
                    TarjetaBlanca(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CampoEtiquetado(
                            etiqueta: 'URL del servidor',
                            child: TextField(
                              controller: _url,
                              keyboardType: TextInputType.url,
                              style: AppText.monoMd,
                              decoration: decoracionCampo(sugerencia: AppConfig.defaultServerUrl),
                            ),
                          ),
                          const SizedBox(height: 16),
                          BotonPrincipal(texto: 'Guardar', onPressed: _guardar),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (identificado) ...[
                      if (nombre != null) _TarjetaPerfil(nombre: nombre, codigo: sesion?.codigo ?? '', lotes: lotes, pagos: pagos),
                      const SizedBox(height: 16),
                      BotonPrincipal(
                        texto: 'Cerrar sesión',
                        icono: 'logout',
                        fondo: AppColors.secondaryContainer,
                        colorTexto: AppColors.onSecondaryContainer,
                        onPressed: _cerrarSesion,
                      ),
                      const SizedBox(height: 8),
                      Text('Cambiar de código de productor', style: AppText.bodyMd, textAlign: TextAlign.center),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado permanente de la conexión con el servidor: Online u Offline.
class _EstadoServidor extends ConsumerWidget {
  const _EstadoServidor();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(conexionProvider);
    final colorTexto = online ? AppColors.onSecondaryContainer : AppColors.onErrorContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: online ? AppColors.secondaryContainer : AppColors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          MsIcon(online ? 'cloud_done' : 'cloud_off', size: 20, color: colorTexto),
          const SizedBox(width: 10),
          Text(online ? 'Online' : 'Offline', style: AppText.labelMd.copyWith(color: colorTexto)),
          const Spacer(),
          Text(
            online ? 'Conectado al servidor' : 'Sin respuesta del servidor',
            style: AppText.labelSm.copyWith(color: colorTexto),
          ),
        ],
      ),
    );
  }
}

/// Perfil del productor con estadísticas sencillas.
class _TarjetaPerfil extends StatelessWidget {
  const _TarjetaPerfil({required this.nombre, required this.codigo, required this.lotes, required this.pagos});

  final String nombre;
  final String codigo;
  final List<Lot> lotes;
  final List<Pago> pagos;

  @override
  Widget build(BuildContext context) {
    final aceptados = lotes.where((l) => l.etapa == EtapaLote.aceptado).toList();
    final kilos = aceptados.fold<double>(0, (suma, l) => suma + (l.pesoNeto ?? 0));
    final iniciales = nombre
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return TarjetaBlanca(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
                child: Center(
                  child: Text(iniciales, style: AppText.titleMd.copyWith(color: AppColors.onPrimaryContainer)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombre, style: AppText.headlineSm),
                    Text(codigo, style: AppText.monoMd.copyWith(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(child: _Estadistica(valor: '${aceptados.length}', etiqueta: 'Lotes aceptados')),
              Expanded(child: _Estadistica(valor: kilos % 1 == 0 ? kilos.toStringAsFixed(0) : kilos.toStringAsFixed(1), etiqueta: 'Kilos netos')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _Estadistica(valor: '${pagos.length}', etiqueta: 'Pagos recibidos')),
              Expanded(
                child: _Estadistica(
                  valor: pagos.isEmpty ? '-' : fechaCorta(pagos.first.fecha),
                  etiqueta: 'Último pago',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Estadistica extends StatelessWidget {
  const _Estadistica({required this.valor, required this.etiqueta});

  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(valor, style: AppText.titleMd),
          Text(etiqueta, style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
        ],
      );
}
