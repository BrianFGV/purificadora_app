import 'package:flutter/material.dart';

/// Pantalla de configuración mostrada cuando Supabase no está listo.
class ClientsSetupPage extends StatelessWidget {
  const ClientsSetupPage({
    super.key,
    required this.initializationFailed,
    required this.onTryOffline,
  });

  final bool initializationFailed;
  final VoidCallback onTryOffline;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: initializationFailed
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  initializationFailed
                      ? Icons.cloud_off_outlined
                      : Icons.settings_outlined,
                  size: 56,
                  color: initializationFailed
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF0277BD),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                initializationFailed
                    ? 'No se pudo conectar a Supabase'
                    : 'Configurando conexión…',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                initializationFailed
                    ? 'Verifica tus credenciales de Supabase en el archivo de configuración.'
                    : 'Espera un momento mientras se establece la conexión.',
                style: const TextStyle(color: Colors.black54, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (initializationFailed)
                ElevatedButton.icon(
                  onPressed: onTryOffline,
                  icon: const Icon(Icons.wifi_off_outlined),
                  label: const Text('Usar modo local de prueba'),
                )
              else ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: onTryOffline,
                  icon: const Icon(Icons.fast_forward),
                  label: const Text('Saltar a modo local'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
