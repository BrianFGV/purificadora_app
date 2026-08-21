import '../entities/client.dart';
import '../repositories/client_repository.dart';

class CreateClient {
  const CreateClient(this._repository);

  final ClientRepository _repository;

  Future<Client> call(Client client) => _repository.createClient(client);
}
