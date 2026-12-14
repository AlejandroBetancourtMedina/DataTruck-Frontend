class UsuarioCrear {
  final String nombreUsuario;
  final String nombres;
  final String apellidos;
  final String? rut;
  final String? telefono;
  final String contrasenaTemporal;

  const UsuarioCrear({
    required this.nombreUsuario,
    required this.nombres,
    required this.apellidos,
    this.rut,
    this.telefono,
    required this.contrasenaTemporal,
  });

  Map<String, dynamic> toJson() {
    return {
      'nombre_usuario': nombreUsuario,
      'nombres': nombres,
      'apellidos': apellidos,
      'rut': rut,
      'telefono': telefono,
      'contrasena_temporal': contrasenaTemporal,
    };
  }
}
