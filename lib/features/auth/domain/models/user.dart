class User {
  final String id;
  final String username;
  final int usuarioId;
  final String nombres;
  final String apellidos;
  final String rol;
  final bool activo;

  const User({
    required this.id,
    required this.username,
    required this.usuarioId,
    required this.nombres,
    required this.apellidos,
    required this.rol,
    required this.activo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      usuarioId: json['usuario_id'] as int,
      nombres: json['nombres'] as String,
      apellidos: json['apellidos'] as String,
      rol: json['rol'] as String,
      activo: json['activo'] as bool,
    );
  }

  String get nombreCompleto => '$nombres $apellidos';

  bool get esSuperadministrador => activo && rol == 'SUPERADMINISTRADOR';

  bool get esConductor => activo && rol == 'CONDUCTOR';
}
