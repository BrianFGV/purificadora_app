import '../entities/client.dart';

abstract interface class ClientRepository {
  Future<List<Client>> getClients();
  Future<Client> createClient(Client client);
  Future<Client> updateClient(Client client);
  Future<void> deleteClient(String id);
}
