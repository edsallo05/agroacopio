import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/codigo_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../viewmodels/session_viewmodel.dart';
import 'settings_view.dart';
import 'widgets/common.dart';

/// Pantalla 1: ingreso con el código de productor (PRD-0000).
/// Las tres letras y los cuatro dígitos van en campos separados, así el teclado
/// cambia solo: texto para las letras y numérico para los dígitos.
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _letras = TextEditingController();
  final _digitos = TextEditingController();
  final _digitosNodo = FocusNode();
  String? _error;
  bool _enviando = false;

  @override
  void dispose() {
    _letras.dispose();
    _digitos.dispose();
    _digitosNodo.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final letras = _letras.text.trim();
    final digitos = _digitos.text.trim();
    if (letras.length != 3 || digitos.length != 4) {
      setState(() => _error = 'Escribe el código completo, por ejemplo PRD-0003.');
      return;
    }
    setState(() {
      _enviando = true;
      _error = null;
    });
    final error = await ref.read(sessionProvider.notifier).ingresar('$letras-$digitos');
    if (!mounted) return;
    setState(() {
      _enviando = false;
      _error = error;
    });
  }

  Widget _campoCodigo() => Row(
        children: [
          SizedBox(
            width: 96,
            child: TextField(
              controller: _letras,
              autofocus: true,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              style: AppText.monoMd,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[A-Za-z]')),
                LengthLimitingTextInputFormatter(3),
                MayusculasFormatter(),
              ],
              decoration: decoracionCampo(sugerencia: 'PRD'),
              onChanged: (v) {
                if (v.length == 3) _digitosNodo.requestFocus();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('-', style: AppText.monoMd),
          ),
          Expanded(
            child: TextField(
              controller: _digitos,
              focusNode: _digitosNodo,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: AppText.monoMd,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: decoracionCampo(sugerencia: '0000'),
              onSubmitted: (_) => _entrar(),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          actions: [
            IconButton(
              tooltip: 'Configuración',
              onPressed: () => abrirConfiguracion(context),
              icon: const MsIcon('settings'),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.outlineVariant),
                              boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 3))],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset('assets/icon/icon.png', width: 80, height: 80, fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('AgroAcopio', style: AppText.displayMobile),
                          const SizedBox(height: 4),
                          Text('Productores', style: AppText.bodyMd),
                          const SizedBox(height: 32),
                          TarjetaBlanca(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CampoEtiquetado(etiqueta: 'Código de productor', child: _campoCodigo()),
                                const SizedBox(height: 8),
                                Text('Tu código te lo entrega el centro de acopio.', style: AppText.bodyMd),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  Text(_error!, style: AppText.bodyMd.copyWith(color: AppColors.error)),
                                ],
                                const SizedBox(height: 24),
                                BotonPrincipal(
                                  texto: _enviando ? 'Entrando...' : 'Entrar',
                                  onPressed: _enviando ? null : _entrar,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Text('Centro de Acopio Agrícola', style: AppText.bodyMd),
              ],
            ),
          ),
        ),
      );
}
