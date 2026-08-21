import '../../domain/entities/client.dart';

class ClientModel extends Client {
  const ClientModel({
    required super.id,
    required super.name,
    required super.alias,
    required super.municipio,
    required super.colonia,
    required super.calle,
    required super.cp,
    required super.numExt,
    required super.numInt,
    required super.phone,
    required super.email,
    required super.password,
    required super.rfc,
    required super.regimen,
    required super.latitude,
    required super.longitude,
    required super.clientType,
    required super.applyPromo,
    required super.comments,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    required super.deletedAt,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'] as String,
      name: json['name'] as String,
      alias: json['alias'] as String,
      municipio: (json['municipio'] as String?) ?? '',
      colonia: (json['colonia'] as String?) ?? '',
      calle: (json['calle'] as String?) ?? '',
      cp: (json['cp'] as String?) ?? '',
      numExt: (json['num_ext'] as String?) ?? '',
      numInt: (json['num_int'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      password: (json['password'] as String?) ?? '',
      rfc: (json['rfc'] as String?) ?? '',
      regimen: (json['regimen'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      clientType: (json['client_type'] as String?) ?? 'normal',
      applyPromo: (json['apply_promo'] as bool?) ?? false,
      comments: (json['comments'] as String?) ?? '',
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
      deletedAt: DateTime.tryParse(json['deleted_at'] as String? ?? ''),
    );
  }

  static Map<String, dynamic> toInsertJson(Client c) => _writableFields(c);
  static Map<String, dynamic> toUpdateJson(Client c) => _writableFields(c);

  static Map<String, dynamic> _writableFields(Client c) => {
    'name': c.name.trim(),
    'alias': c.alias.trim(),
    'municipio': c.municipio.trim(),
    'colonia': c.colonia.trim(),
    'calle': c.calle.trim(),
    'cp': c.cp.trim(),
    'num_ext': c.numExt.trim(),
    'num_int': c.numInt.trim(),
    'phone': c.phone.trim(),
    'email': c.email.trim(),
    'password': c.password.trim(),
    'rfc': c.rfc.trim(),
    'regimen': c.regimen.trim(),
    'latitude': c.latitude,
    'longitude': c.longitude,
    'client_type': c.clientType,
    'apply_promo': c.applyPromo,
    'comments': c.comments.trim(),
    'is_active': c.isActive,
  };
}
