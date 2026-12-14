import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../domain/models/usuario_crear.dart';
import '../providers/usuario_provider.dart';

class CrearUsuarioPage extends ConsumerStatefulWidget {
  const CrearUsuarioPage({super.key});

  @override
  ConsumerState<CrearUsuarioPage> createState() => _CrearUsuarioPageState();
}

class _CrearUsuarioPageState extends ConsumerState<CrearUsuarioPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _rutController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();

  bool _ocultarContrasena = true;

  static const _colorPrincipal = Color(0xFF17365D);

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidosController.dispose();
    _rutController.dispose();
    _telefonoController.dispose();
    _usuarioController.dispose();
    _contrasenaController.dispose();

    super.dispose();
  }

  String? _campoOpcional(String valor) {
    final texto = valor.trim();
    return texto.isEmpty ? null : texto;
  }

  Future<void> _registrarUsuario() async {
    if (ref.read(usuarioProvider).isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final usuario = UsuarioCrear(
      nombres: _nombresController.text.trim(),
      apellidos: _apellidosController.text.trim(),
      rut: _campoOpcional(_rutController.text),
      telefono: _campoOpcional(_telefonoController.text),
      nombreUsuario: _usuarioController.text.trim().toLowerCase(),
      contrasenaTemporal: _contrasenaController.text,
    );

    await ref.read(usuarioProvider.notifier).crearUsuario(usuario);
  }

  String _obtenerMensajeError(Object error) {
    if (error is DioException) {
      switch (error.response?.statusCode) {
        case 401:
          return 'Tu sesión ha expirado. Inicia sesión nuevamente.';
        case 403:
          return 'No tienes permisos para registrar conductores.';
        case 409:
          return 'El nombre de usuario o RUT ya está registrado.';
        case 422:
          return 'Revisa los datos ingresados.';
        case 503:
          return 'El registro no está disponible temporalmente.';
        case 500:
          return 'No fue posible completar el registro.';
        default:
          return 'No se pudo confirmar el registro. Verifica la conexión antes de reintentar.';
      }
    }

    return 'Ocurrió un error inesperado.';
  }

  InputDecoration _decoracion(String etiqueta, IconData icono) {
    return InputDecoration(
      labelText: etiqueta,
      prefixIcon: Icon(icono),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(usuarioProvider);
    final guardando = estado.isLoading;

    ref.listen(usuarioProvider, (anterior, siguiente) {
      if (siguiente.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(_obtenerMensajeError(siguiente.error!)),
          ),
        );
      } else if (siguiente.hasValue && siguiente.value != null) {
        final usuario = siguiente.value!;

        _formKey.currentState?.reset();

        _nombresController.clear();
        _apellidosController.clear();
        _rutController.clear();
        _telefonoController.clear();
        _usuarioController.clear();
        _contrasenaController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              'Conductor ${usuario.nombreUsuario} registrado correctamente.',
            ),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Registrar conductor'),
        backgroundColor: _colorPrincipal,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 64,
                  color: _colorPrincipal,
                ),

                const SizedBox(height: 12),

                const Text(
                  'Nuevo conductor',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Complete los datos de la cuenta.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 28),

                // Nombres
                TextFormField(
                  controller: _nombresController,
                  enabled: !guardando,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoracion('Nombres *', Icons.person_outline),
                  validator: (valor) {
                    if (valor == null || valor.trim().length < 2) {
                      return 'Ingrese los nombres';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // Apellidos
                TextFormField(
                  controller: _apellidosController,
                  enabled: !guardando,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoracion('Apellidos *', Icons.person_outline),
                  validator: (valor) {
                    if (valor == null || valor.trim().length < 2) {
                      return 'Ingrese los apellidos';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // RUT
                TextFormField(
                  controller: _rutController,
                  enabled: !guardando,
                  maxLength: 12,
                  decoration: _decoracion(
                    'RUT (opcional)',
                    Icons.badge_outlined,
                  ),
                ),

                const SizedBox(height: 12),

                // Teléfono
                TextFormField(
                  controller: _telefonoController,
                  enabled: !guardando,
                  maxLength: 20,
                  keyboardType: TextInputType.phone,
                  decoration: _decoracion(
                    'Teléfono (opcional)',
                    Icons.phone_outlined,
                  ),
                ),

                const SizedBox(height: 12),

                // Nombre de usuario
                TextFormField(
                  controller: _usuarioController,
                  enabled: !guardando,
                  maxLength: 100,
                  autocorrect: false,
                  decoration: _decoracion(
                    'Nombre de usuario *',
                    Icons.account_circle_outlined,
                  ),
                  validator: (valor) {
                    final usuario = valor?.trim().toLowerCase() ?? '';

                    if (usuario.length < 3) {
                      return 'Ingrese al menos 3 caracteres';
                    }

                    if (!RegExp(r'^[a-z0-9._-]+$').hasMatch(usuario)) {
                      return 'Utilice letras sin tildes, números, punto, guion o guion bajo';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // Contraseña temporal
                TextFormField(
                  controller: _contrasenaController,
                  enabled: !guardando,
                  maxLength: 99,
                  obscureText: _ocultarContrasena,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration:
                      _decoracion(
                        'Contraseña temporal *',
                        Icons.lock_outline,
                      ).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultarContrasena
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _ocultarContrasena = !_ocultarContrasena;
                            });
                          },
                        ),
                      ),
                  validator: (valor) {
                    if (valor == null || valor.length < 8) {
                      return 'Ingrese al menos 8 caracteres';
                    }

                    if (!RegExp(r'[A-Z]').hasMatch(valor) ||
                        !RegExp(r'[a-z]').hasMatch(valor) ||
                        !RegExp(r'[0-9]').hasMatch(valor) ||
                        !RegExp(r'[^A-Za-z0-9\s]').hasMatch(valor)) {
                      return 'Incluya mayúsculas, minúsculas, números y símbolos';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Rol asignado
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E9F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const ListTile(
                    leading: Icon(
                      Icons.verified_user_outlined,
                      color: _colorPrincipal,
                    ),
                    title: Text('Rol: Conductor'),
                    subtitle: Text('Asignado automáticamente por el sistema.'),
                  ),
                ),

                const SizedBox(height: 24),

                // Botón registrar
                ElevatedButton.icon(
                  onPressed: guardando ? null : _registrarUsuario,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _colorPrincipal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: guardando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    guardando ? 'Registrando...' : 'Registrar conductor',
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'El conductor deberá cambiar su contraseña en el primer inicio de sesión.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
