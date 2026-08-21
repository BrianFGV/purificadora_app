import 'package:flutter/foundation.dart';

import '../../domain/entities/client.dart';
import '../../domain/errors/client_exception.dart';
import '../../domain/usecases/create_client.dart';
import '../../domain/usecases/delete_client.dart';
import '../../domain/usecases/get_clients.dart';
import '../../domain/usecases/update_client.dart';

enum ClientsViewStatus { initial, loading, ready, failure }

class ClientsController extends ChangeNotifier {
  ClientsController({
    required GetClients getClients,
    required CreateClient createClient,
    required UpdateClient updateClient,
    required DeleteClient deleteClient,
  })  : _getClients = getClients,
        _createClient = createClient,
        _updateClient = updateClient,
        _deleteClient = deleteClient;

  final GetClients _getClients;
  final CreateClient _createClient;
  final UpdateClient _updateClient;
  final DeleteClient _deleteClient;

  ClientsViewStatus _status = ClientsViewStatus.initial;
  List<Client> _clients = const [];
  String? _errorMessage;
  String? _operationError;
  bool _isSubmitting = false;
  bool _isDisposed = false;

  ClientsViewStatus get status => _status;
  List<Client> get clients => List.unmodifiable(_clients);
  String? get errorMessage => _errorMessage;
  String? get operationError => _operationError;
  bool get isSubmitting => _isSubmitting;

  Future<void> loadClients() async {
    _status = ClientsViewStatus.loading;
    _errorMessage = null;
    _notifySafely();
    try {
      _clients = await _getClients();
      _status = ClientsViewStatus.ready;
    } catch (error) {
      _status = ClientsViewStatus.failure;
      _errorMessage = _messageFor(error);
    }
    _notifySafely();
  }

  Future<bool> createClient(Client client) async {
    return _runMutation(() async {
      final created = await _createClient(client);
      _clients = [..._clients, created]..sort(_sortByName);
    });
  }

  Future<bool> updateClient(Client client) async {
    return _runMutation(() async {
      final updated = await _updateClient(client);
      _clients = _clients
          .map((c) => c.id == updated.id ? updated : c)
          .toList()
        ..sort(_sortByName);
    });
  }

  Future<bool> deleteClient(String id) async {
    return _runMutation(() async {
      await _deleteClient(id);
      _clients = _clients.where((c) => c.id != id).toList();
    });
  }

  Future<bool> _runMutation(Future<void> Function() operation) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _operationError = null;
    _notifySafely();
    try {
      await operation();
      _status = ClientsViewStatus.ready;
      return true;
    } catch (error) {
      _operationError = _messageFor(error);
      return false;
    } finally {
      _isSubmitting = false;
      _notifySafely();
    }
  }

  String _messageFor(Object error) {
    if (error is ClientException) return error.message;
    return 'Ocurrió un error inesperado. Intenta nuevamente.';
  }

  static int _sortByName(Client a, Client b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());

  void _notifySafely() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
