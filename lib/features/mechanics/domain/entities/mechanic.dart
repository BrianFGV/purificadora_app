class Mechanic {
  final String id;
  final String nombre;
  final String direccion;
  final String telefono;

  const Mechanic({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.telefono,
  });

  Mechanic copyWith({
    String? id,
    String? nombre,
    String? direccion,
    String? telefono,
  }) {
    return Mechanic(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
    );
  }

  factory Mechanic.fromJson(Map<String, dynamic> json) {
    return Mechanic(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      direccion: json['direccion'] as String,
      telefono: json['telefono'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'direccion': direccion,
      'telefono': telefono,
    };
  }
}
