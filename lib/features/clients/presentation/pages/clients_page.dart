import 'package:flutter/material.dart';

import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/usecases/create_client.dart';
import '../../domain/usecases/delete_client.dart';
import '../../domain/usecases/get_clients.dart';
import '../../domain/usecases/update_client.dart';
import '../../../../widgets/toast_helper.dart';
import '../controllers/clients_controller.dart';
import '../widgets/client_form_dialog.dart';
import '../widgets/clients_table.dart';

class ClientsPage extends StatefulWidget {
  const ClientsPage({
    super.key,
    required this.repository,
    this.isOfflineMode = false,
    this.onExitOfflineMode,
  });

  final ClientRepository repository;
  final bool isOfflineMode;
  final VoidCallback? onExitOfflineMode;

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  late final ClientsController _controller;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller = ClientsController(
      getClients: GetClients(widget.repository),
      createClient: CreateClient(widget.repository),
      updateClient: UpdateClient(widget.repository),
      deleteClient: DeleteClient(widget.repository),
    );
    _controller.loadClients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final filtered = _filterClients(_controller.clients);
        return RefreshIndicator(
          onRefresh: _controller.loadClients,
          child: ListView(
            padding: const EdgeInsets.all(24),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _buildHeader(context),
              if (widget.isOfflineMode) ...[
                const SizedBox(height: 16),
                _buildOfflineBanner(),
              ],
              const SizedBox(height: 24),
              _buildSearchAndSummary(filtered.length),
              const SizedBox(height: 16),
              _buildContent(filtered),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Catálogo de Clientes',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2B528A),
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Registra y administra la información de cada cliente.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _controller.isSubmitting ? null : _openCreateDialog,
          icon: const Icon(Icons.person_add),
          label: const Text('Nuevo cliente'),
        ),
      ],
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Icon(Icons.wifi_off_outlined, color: Color(0xFFB45309)),
          const Text(
            'Modo local de prueba: los cambios se perderán al cerrar la aplicación.',
            style: TextStyle(
              color: Color(0xFF92400E),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.onExitOfflineMode != null)
            TextButton(
              onPressed: widget.onExitOfflineMode,
              child: const Text('Ver configuración de Supabase'),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchAndSummary(int visibleCount) {
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: constraints.maxWidth < 400 ? constraints.maxWidth : 420,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, alias, teléfono o colonia…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Chip(
            avatar: const Icon(Icons.people_outline, size: 18),
            label: Text(
              _query.trim().isEmpty
                  ? '${_controller.clients.length} clientes'
                  : '$visibleCount resultados',
            ),
          ),
          if (_controller.isSubmitting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(List<Client> clients) {
    switch (_controller.status) {
      case ClientsViewStatus.initial:
      case ClientsViewStatus.loading:
        return const SizedBox(
          height: 240,
          child: Center(child: CircularProgressIndicator()),
        );
      case ClientsViewStatus.failure:
        return _ErrorState(
          message: _controller.errorMessage ??
              'No fue posible cargar los clientes.',
          onRetry: _controller.loadClients,
        );
      case ClientsViewStatus.ready:
        if (clients.isEmpty) {
          return _EmptyState(
            isSearching: _query.trim().isNotEmpty,
            onCreate: _controller.isSubmitting ? null : _openCreateDialog,
          );
        }
        return ClientsTable(
          clients: clients,
          onEdit: _openEditDialog,
          onDelete: _confirmDelete,
          actionsEnabled: !_controller.isSubmitting,
        );
    }
  }

  List<Client> _filterClients(List<Client> clients) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return clients;
    return clients.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.alias.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.colonia.toLowerCase().contains(q) ||
          c.municipio.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> _openCreateDialog() async {
    final client = await ClientFormDialog.show(context);
    if (client == null || !mounted) return;
    final ok = await _controller.createClient(client);
    if (!mounted) return;
    ToastHelper.show(
      context,
      ok
          ? 'Cliente registrado correctamente.'
          : _controller.operationError ?? 'No fue posible registrar el cliente.',
      type: ok ? ToastType.success : ToastType.error,
    );
  }

  Future<void> _openEditDialog(Client current) async {
    final client = await ClientFormDialog.show(context, client: current);
    if (client == null || !mounted) return;
    final ok = await _controller.updateClient(client);
    if (!mounted) return;
    ToastHelper.show(
      context,
      ok
          ? 'Cliente actualizado correctamente.'
          : _controller.operationError ??
              'No fue posible actualizar el cliente.',
      type: ok ? ToastType.success : ToastType.error,
    );
  }

  Future<void> _confirmDelete(Client client) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar cliente'),
        content: Text(
          '¿Deseas eliminar "${client.name}"? Se ocultará del catálogo, pero se conservará en el historial.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await _controller.deleteClient(client.id);
    if (!mounted) return;
    ToastHelper.show(
      context,
      ok
          ? 'Cliente eliminado correctamente.'
          : _controller.operationError ?? 'No fue posible eliminar el cliente.',
      type: ok ? ToastType.success : ToastType.error,
    );
  }
}

// ── Empty / Error states ───────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isSearching, required this.onCreate});

  final bool isSearching;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
        child: Column(
          children: [
            Icon(
              isSearching ? Icons.search_off : Icons.people_outline,
              size: 48,
              color: Colors.black38,
            ),
            const SizedBox(height: 12),
            Text(
              isSearching
                  ? 'No encontramos clientes con ese criterio.'
                  : 'Aún no hay clientes registrados.',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (!isSearching) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.person_add),
                label: const Text('Registrar el primer cliente'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined,
                size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
