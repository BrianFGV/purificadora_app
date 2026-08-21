import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import 'data/datasources/client_remote_data_source.dart';
import 'data/repositories/client_repository_impl.dart';
import 'data/repositories/in_memory_client_repository.dart';
import 'domain/entities/client.dart';
import 'presentation/pages/clients_page.dart';
import 'presentation/pages/clients_setup_page.dart';

abstract final class ClientsModule {
  static final _offlineRepository = InMemoryClientRepository(
    initialClients: const [
      Client(
        id: 'local-demo-client-1',
        name: 'María Contreras',
        alias: 'Carmen Lezama',
        municipio: 'Hermosillo',
        colonia: 'Centro',
        calle: 'Av. Serdán',
        cp: '83000',
        numExt: '145',
        numInt: '',
        phone: '6621089827',
        email: 'maria@ejemplo.com',
        password: '••••••••',
        rfc: '',
        regimen: '',
        latitude: 29.0730,
        longitude: -110.9559,
        clientType: 'especial',
        applyPromo: false,
        comments: 'Entregar en la mañana, portón azul.',
        isActive: true,
      ),
      Client(
        id: 'local-demo-client-2',
        name: 'Juanita Pérez',
        alias: 'Juanita',
        municipio: 'Hermosillo',
        colonia: 'Villa de Seris',
        calle: 'Calle Morelos',
        cp: '83100',
        numExt: '22',
        numInt: 'B',
        phone: '6621632710',
        email: '',
        password: '',
        rfc: '',
        regimen: '',
        latitude: 0.0,
        longitude: 0.0,
        clientType: 'normal',
        applyPromo: true,
        comments: '',
        isActive: true,
      ),
    ],
  );

  static Widget buildPage({Key? key}) => _ClientsGateway(key: key);
}

class _ClientsGateway extends StatefulWidget {
  const _ClientsGateway({super.key});

  @override
  State<_ClientsGateway> createState() => _ClientsGatewayState();
}

class _ClientsGatewayState extends State<_ClientsGateway> {
  bool _useOfflineMode = false;

  @override
  Widget build(BuildContext context) {
    if (_useOfflineMode) {
      return ClientsPage(
        key: const ValueKey('clients-offline'),
        repository: ClientsModule._offlineRepository,
        isOfflineMode: true,
        onExitOfflineMode: () => setState(() => _useOfflineMode = false),
      );
    }

    if (!SupabaseConfig.isReady) {
      return ClientsSetupPage(
        key: const ValueKey('clients-setup'),
        initializationFailed: SupabaseConfig.initializationError != null,
        onTryOffline: () => setState(() => _useOfflineMode = true),
      );
    }

    final dataSource = SupabaseClientRemoteDataSource(
      Supabase.instance.client,
    );
    return ClientsPage(
      key: const ValueKey('clients-online'),
      repository: ClientRepositoryImpl(dataSource),
    );
  }
}
