class Advertising {
  final String id;
  final String sucursal;
  final String nombre;
  final String ubicacion;
  final String tipo;
  final DateTime? fechaIns;
  final DateTime? sigCambio;
  final bool status;

  const Advertising({
    required this.id,
    required this.sucursal,
    required this.nombre,
    required this.ubicacion,
    required this.tipo,
    this.fechaIns,
    this.sigCambio,
    required this.status,
  });

  Advertising copyWith({
    String? id,
    String? sucursal,
    String? nombre,
    String? ubicacion,
    String? tipo,
    DateTime? fechaIns,
    DateTime? sigCambio,
    bool? status,
  }) {
    return Advertising(
      id: id ?? this.id,
      sucursal: sucursal ?? this.sucursal,
      nombre: nombre ?? this.nombre,
      ubicacion: ubicacion ?? this.ubicacion,
      tipo: tipo ?? this.tipo,
      fechaIns: fechaIns ?? this.fechaIns,
      sigCambio: sigCambio ?? this.sigCambio,
      status: status ?? this.status,
    );
  }

  factory Advertising.fromJson(Map<String, dynamic> json) {
    return Advertising(
      id: json['id'] as String,
      sucursal: json['sucursal'] as String,
      nombre: json['nombre'] as String,
      ubicacion: json['ubicacion'] as String,
      tipo: json['tipo'] as String,
      fechaIns: json['fecha_ins'] != null ? DateTime.parse(json['fecha_ins'] as String) : null,
      sigCambio: json['sig_cambio'] != null ? DateTime.parse(json['sig_cambio'] as String) : null,
      status: json['status'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sucursal': sucursal,
      'nombre': nombre,
      'ubicacion': ubicacion,
      'tipo': tipo,
      'fecha_ins': fechaIns?.toIso8601String(),
      'sig_cambio': sigCambio?.toIso8601String(),
      'status': status,
    };
  }
}
