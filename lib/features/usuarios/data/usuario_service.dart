import '../../../core/network/api_client.dart';
import '../domain/models/usuario_crear.dart';
import '../domain/models/usuario_respuesta.dart';

class UsuarioService {
  final ApiClient apiClient;

  const UsuarioService({required this.apiClient});

  Future<UsuarioRespuesta> crearUsuario(UsuarioCrear usuario) async {
    final response = await apiClient.dio.post(
      '/usuarios',
      data: usuario.toJson(),
    );

    return UsuarioRespuesta.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
