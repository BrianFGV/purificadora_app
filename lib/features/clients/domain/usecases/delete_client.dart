import '../repositories/client_repository.dart';

class DeleteClient {
  const DeleteClient(this._repository);

  final ClientRepository _repository;

  Future<void> call(String id) => _repository.deleteClient(id);
}
