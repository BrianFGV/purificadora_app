import '../../domain/entities/client.dart';
import '../../domain/errors/client_exception.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/validation/client_validators.dart';

class InMemoryClientRepository implements ClientRepository {
  InMemoryClientRepository({List<Client> initialClients = const []})
      : _clients = [...initialClients];

  final List<Client> _clients;

  @override
  Future<List<Client>> getClients() async {
    return _clients.where((c) => c.deletedAt == null).toList()
      ..sort(_sortByName);
  }

  @override
  Future<Client> createClient(Client client) async {
    _validate(client);
    final now = DateTime.now();
    final created = _copy(
      client,
      id: 'local-${now.microsecondsSinceEpoch}',
      createdAt: now,
      updatedAt: now,
    );
    _clients.add(created);
    return created;
  }

  @override
  Future<Client> updateClient(Client client) async {
    final index = _clients.indexWhere(
      (c) => c.id == client.id && c.deletedAt == null,
    );
    if (index == -1) {
      throw const ClientException('El cliente que intentas editar no existe.');
    }
    _validate(client);
    final updated = _copy(
      client,
      createdAt: _clients[index].createdAt,
      updatedAt: DateTime.now(),
    );
    _clients[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteClient(String id) async {
    final index = _clients.indexWhere(
      (c) => c.id == id && c.deletedAt == null,
    );
    if (index == -1) {
      throw const ClientException(
        'El cliente que intentas eliminar no existe.',
      );
    }
    final current = _clients[index];
    _clients[index] = _copy(
      current,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
      deletedAt: DateTime.now(),
    );
  }

  void _validate(Client c) {
    final error =
        ClientValidators.name(c.name) ??
        ClientValidators.alias(c.alias) ??
        ClientValidators.phone(c.phone) ??
        ClientValidators.email(c.email) ??
        ClientValidators.cp(c.cp);
    if (error != null) throw ClientException(error);
  }

  Client _copy(
    Client c, {
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Client(
      id: id ?? c.id,
      name: c.name.trim(),
      alias: c.alias.trim(),
      municipio: c.municipio.trim(),
      colonia: c.colonia.trim(),
      calle: c.calle.trim(),
      cp: c.cp.trim(),
      numExt: c.numExt.trim(),
      numInt: c.numInt.trim(),
      phone: ClientValidators.normalizePhone(c.phone),
      email: c.email.trim(),
      password: c.password.trim(),
      rfc: c.rfc.trim(),
      regimen: c.regimen.trim(),
      latitude: c.latitude,
      longitude: c.longitude,
      clientType: c.clientType,
      applyPromo: c.applyPromo,
      comments: c.comments.trim(),
      isActive: c.isActive,
      createdAt: createdAt ?? c.createdAt,
      updatedAt: updatedAt ?? c.updatedAt,
      deletedAt: deletedAt ?? c.deletedAt,
    );
  }

  static int _sortByName(Client a, Client b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
}
