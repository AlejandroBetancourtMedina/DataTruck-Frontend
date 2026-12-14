import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/usuario_service.dart';
import '../../domain/models/usuario_crear.dart';
import '../../domain/models/usuario_respuesta.dart';

final usuarioServiceProvider = Provider<UsuarioService>((ref) {
  return UsuarioService(apiClient: ref.watch(apiClientProvider));
});

final usuarioProvider =
    AsyncNotifierProvider<UsuarioNotifier, UsuarioRespuesta?>(
      UsuarioNotifier.new,
    );

class UsuarioNotifier extends AsyncNotifier<UsuarioRespuesta?> {
  @override
  UsuarioRespuesta? build() => null;

  Future<void> crearUsuario(UsuarioCrear usuario) async {
    if (state.isLoading) return;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      return await ref.read(usuarioServiceProvider).crearUsuario(usuario);
    });
  }

  void limpiarEstado() {
    state = const AsyncData(null);
  }
}
