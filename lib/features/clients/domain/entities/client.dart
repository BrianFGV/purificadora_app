class Client {
  const Client({
    this.id = '',
    required this.name,
    required this.alias,
    required this.municipio,
    required this.colonia,
    required this.calle,
    required this.cp,
    required this.numExt,
    this.numInt = '',
    required this.phone,
    required this.email,
    required this.password,
    this.rfc = '',
    this.regimen = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.clientType = 'normal',
    this.applyPromo = false,
    this.comments = '',
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final String id;

  // Identificación
  final String name;
  final String alias;

  // Dirección
  final String municipio;
  final String colonia;
  final String calle;
  final String cp;
  final String numExt;
  final String numInt;

  // Contacto
  final String phone;
  final String email;
  final String password;

  // Fiscal
  final String rfc;
  final String regimen;

  // Geolocalización
  final double latitude;
  final double longitude;

  // Clasificación
  final String clientType; // 'normal' | 'especial'
  final bool applyPromo;

  // Notas
  final String comments;

  // Status / auditoría
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
}
