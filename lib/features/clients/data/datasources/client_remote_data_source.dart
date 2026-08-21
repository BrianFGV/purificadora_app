import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/client.dart';
import '../models/client_model.dart';

abstract interface class ClientRemoteDataSource {
  Future<List<ClientModel>> getClients();
  Future<ClientModel> createClient(Client client);
  Future<ClientModel> updateClient(Client client);
  Future<void> deleteClient(String id);
}

class SupabaseClientRemoteDataSource implements ClientRemoteDataSource {
  SupabaseClientRemoteDataSource(this._client);

  static const String _table = 'clients';
  final SupabaseClient _client;

  @override
  Future<List<ClientModel>> getClients() async {
    final response = await _client
        .from(_table)
        .select()
        .isFilter('deleted_at', null)
        .order('name');

    return response
        .map((row) => ClientModel.fromJson(row))
        .toList(growable: false);
  }

  @override
  Future<ClientModel> createClient(Client client) async {
    final response = await _client
        .from(_table)
        .insert(ClientModel.toInsertJson(client))
        .select()
        .single();
    return ClientModel.fromJson(response);
  }

  @override
  Future<ClientModel> updateClient(Client client) async {
    final response = await _client
        .from(_table)
        .update(ClientModel.toUpdateJson(client))
        .eq('id', client.id)
        .isFilter('deleted_at', null)
        .select()
        .single();
    return ClientModel.fromJson(response);
  }

  @override
  Future<void> deleteClient(String id) async {
    await _client
        .from(_table)
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .isFilter('deleted_at', null);
  }
}
