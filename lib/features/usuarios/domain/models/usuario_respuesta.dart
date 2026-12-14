class UsuarioRespuesta {
  final int id;
  final String cognitoSub;
  final String nombreUsuario;
  final String nombres;
  final String apellidos;
  final String? rut;
  final String? telefono;
  final String rol;
  final bool activo;

  const UsuarioRespuesta({
    required this.id,
    required this.cognitoSub,
    required this.nombreUsuario,
    required this.nombres,
    required this.apellidos,
    this.rut,
    this.telefono,
    required this.rol,
    required this.activo,
  });

  factory UsuarioRespuesta.fromJson(Map<String, dynamic> json) {
    return UsuarioRespuesta(
      id: json['id'] as int,
      cognitoSub: json['cognito_sub'] as String,
      nombreUsuario: json['nombre_usuario'] as String,
      nombres: json['nombres'] as String,
      apellidos: json['apellidos'] as String,
      rut: json['rut'] as String?,
      telefono: json['telefono'] as String?,
      rol: json['rol'] as String,
      activo: json['activo'] as bool,
    );
  }
}
