import '../entities/client.dart';
import '../repositories/client_repository.dart';

class GetClients {
  const GetClients(this._repository);

  final ClientRepository _repository;

  Future<List<Client>> call() => _repository.getClients();
}
