abstract final class ClientValidators {
  static const List<String> regimenesFiscales = [
    'Régimen Simplificado de Confianza (RESICO)',
    'Régimen de Actividad Empresarial y Profesional',
    'Régimen de Incorporación Fiscal (RIF)',
    'Persona Moral — Régimen General',
    'Sin régimen fiscal',
  ];

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'El nombre es obligatorio';
    if (v.length < 2) return 'Ingresa al menos 2 caracteres';
    if (v.length > 200) return 'Máximo 200 caracteres';
    return null;
  }

  static String? alias(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'El alias es obligatorio';
    if (v.length > 100) return 'Máximo 100 caracteres';
    return null;
  }

  static String? phone(String? value) {
    final normalized = normalizePhone(value ?? '');
    if (normalized.isEmpty) return 'El teléfono es obligatorio';
    if (normalized.length < 10) return 'Ingresa al menos 10 dígitos';
    if (normalized.length > 15) return 'Máximo 15 dígitos';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null; // opcional
    final emailReg = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailReg.hasMatch(v)) return 'Correo inválido';
    return null;
  }

  static String? cp(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null; // opcional
    if (!RegExp(r'^\d{5}$').hasMatch(v)) return 'CP debe tener 5 dígitos';
    return null;
  }

  static String? latitude(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final d = double.tryParse(v);
    if (d == null) return 'Valor numérico inválido';
    if (d < -90 || d > 90) return 'Latitud debe estar entre -90 y 90';
    return null;
  }

  static String? longitude(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final d = double.tryParse(v);
    if (d == null) return 'Valor numérico inválido';
    if (d < -180 || d > 180) return 'Longitud entre -180 y 180';
    return null;
  }

  static String normalizePhone(String value) {
    final trimmed = value.trim();
    final hasPlus = trimmed.startsWith('+');
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return hasPlus ? '+$digits' : digits;
  }
}
