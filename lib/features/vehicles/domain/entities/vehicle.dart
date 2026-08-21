class Vehicle {
  final String id;
  final String negocio; // Can be sucursal
  final String descripcion;
  final String marca;
  final String modelo;
  final int year;
  final String numeroPlaca;
  final double kilometrajeActual;
  final double kmAplicaServicio;
  final int mesesAplicaServicio;
  
  // From table view
  final DateTime? ultServicio;
  final DateTime? sigServicio;
  final double? sigKm;

  const Vehicle({
    required this.id,
    required this.negocio,
    required this.descripcion,
    required this.marca,
    required this.modelo,
    required this.year,
    required this.numeroPlaca,
    required this.kilometrajeActual,
    required this.kmAplicaServicio,
    required this.mesesAplicaServicio,
    this.ultServicio,
    this.sigServicio,
    this.sigKm,
  });

  Vehicle copyWith({
    String? id,
    String? negocio,
    String? descripcion,
    String? marca,
    String? modelo,
    int? year,
    String? numeroPlaca,
    double? kilometrajeActual,
    double? kmAplicaServicio,
    int? mesesAplicaServicio,
    DateTime? ultServicio,
    DateTime? sigServicio,
    double? sigKm,
  }) {
    return Vehicle(
      id: id ?? this.id,
      negocio: negocio ?? this.negocio,
      descripcion: descripcion ?? this.descripcion,
      marca: marca ?? this.marca,
      modelo: modelo ?? this.modelo,
      year: year ?? this.year,
      numeroPlaca: numeroPlaca ?? this.numeroPlaca,
      kilometrajeActual: kilometrajeActual ?? this.kilometrajeActual,
      kmAplicaServicio: kmAplicaServicio ?? this.kmAplicaServicio,
      mesesAplicaServicio: mesesAplicaServicio ?? this.mesesAplicaServicio,
      ultServicio: ultServicio ?? this.ultServicio,
      sigServicio: sigServicio ?? this.sigServicio,
      sigKm: sigKm ?? this.sigKm,
    );
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      negocio: json['negocio'] as String,
      descripcion: json['descripcion'] as String,
      marca: json['marca'] as String,
      modelo: json['modelo'] as String,
      year: json['year'] as int,
      numeroPlaca: json['numero_placa'] as String,
      kilometrajeActual: (json['kilometraje_actual'] as num).toDouble(),
      kmAplicaServicio: (json['km_aplica_servicio'] as num).toDouble(),
      mesesAplicaServicio: json['meses_aplica_servicio'] as int,
      ultServicio: json['ult_servicio'] != null ? DateTime.parse(json['ult_servicio'] as String) : null,
      sigServicio: json['sig_servicio'] != null ? DateTime.parse(json['sig_servicio'] as String) : null,
      sigKm: json['sig_km'] != null ? (json['sig_km'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'negocio': negocio,
      'descripcion': descripcion,
      'marca': marca,
      'modelo': modelo,
      'year': year,
      'numero_placa': numeroPlaca,
      'kilometraje_actual': kilometrajeActual,
      'km_aplica_servicio': kmAplicaServicio,
      'meses_aplica_servicio': mesesAplicaServicio,
      'ult_servicio': ultServicio?.toIso8601String(),
      'sig_servicio': sigServicio?.toIso8601String(),
      'sig_km': sigKm,
    };
  }
}
