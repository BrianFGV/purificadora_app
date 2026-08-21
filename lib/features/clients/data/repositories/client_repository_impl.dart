import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/client.dart';
import '../../domain/errors/client_exception.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/client_remote_data_source.dart';

class ClientRepositoryImpl implements ClientRepository {
  const ClientRepositoryImpl(this._remoteDataSource);

  final ClientRemoteDataSource _remoteDataSource;

  @override
  Future<List<Client>> getClients() => _guard(
    _remoteDataSource.getClients,
    fallbackMessage: 'No fue posible cargar los clientes.',
  );

  @override
  Future<Client> createClient(Client client) => _guard(
    () => _remoteDataSource.createClient(client),
    fallbackMessage: 'No fue posible registrar el cliente.',
  );

  @override
  Future<Client> updateClient(Client client) => _guard(
    () => _remoteDataSource.updateClient(client),
    fallbackMessage: 'No fue posible actualizar el cliente.',
  );

  @override
  Future<void> deleteClient(String id) => _guard(
    () => _remoteDataSource.deleteClient(id),
    fallbackMessage: 'No fue posible eliminar el cliente.',
  );

  Future<T> _guard<T>(
    Future<T> Function() operation, {
    required String fallbackMessage,
  }) async {
    try {
      return await operation();
    } on PostgrestException catch (error) {
      if (error.code == '42501') {
        throw const ClientException(
          'Tu usuario no tiene permisos para realizar esta acción.',
        );
      }
      throw ClientException(fallbackMessage);
    } catch (_) {
      throw ClientException(fallbackMessage);
    }
  }
}
