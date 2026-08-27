import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/toast_helper.dart';

class LogisticsScreen extends StatelessWidget {
  const LogisticsScreen({super.key});

  static const _statusConfig = {
    'pending': ('Pendiente', Color(0xFFF59E0B)),
    'in_progress': ('En progreso', Color(0xFF3B82F6)),
    'completed': ('Completada', Color(0xFF10B981)),
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final routes = state.routes;

        Widget content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Logística y Rutas de Reparto',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87)),
                      const SizedBox(height: 4),
                      Text('${routes.length} rutas registradas',
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black54)),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showRouteDialog(context, state),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nueva Ruta'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Stats (Adaptables con Wrap)
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: _getCardWidth(context),
                  child: StatCard(
                    icon: Icons.route,
                    value: '${routes.length}',
                    label: 'Rutas totales',
                    color: const Color(0xFF3B82F6),
                  ),
                ),
                SizedBox(
                  width: _getCardWidth(context),
                  child: StatCard(
                    icon: Icons.pending_actions,
                    value:
                        '${routes.where((r) => r.status == 'in_progress').length}',
                    label: 'En progreso',
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                SizedBox(
                  width: _getCardWidth(context),
                  child: StatCard(
                    icon: Icons.check_circle,
                    value:
                        '${state.completedDeliveries}/${state.totalDeliveries}',
                    label: 'Entregas completadas',
                    color: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Route Cards o Loading
            if (state.isLoading)
              const Center(
                  child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ))
            else if (routes.isNotEmpty)
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: routes
                    .map((route) => _buildRouteCard(context, state, route))
                    .toList(),
              )
            else
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(48),
                  child: Center(
                    child: Column(
                      children: [
                        const Text('🚚',
                            style:
                                TextStyle(fontSize: 56, color: Colors.black12)),
                        const SizedBox(height: 12),
                        const Text('No hay rutas registradas',
                            style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );

        // Pantalla completa sin división de celular
        return RefreshIndicator(
          onRefresh: () async {
            await state.fetchRoutes();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: content,
          ),
        );
      },
    );
  }

  double _getCardWidth(BuildContext context) {
    double width = MediaQuery.of(context).size.width - 48; // Restando padding lateral
    if (width > 900) return (width - 28) / 3; // 3 columnas en pantallas grandes
    if (width > 600) return (width - 14) / 2; // 2 columnas en tablets
    return width; // 1 columna en móviles
  }

  Widget _buildRouteCard(BuildContext context, AppState state, DeliveryRoute route) {
    final config = _statusConfig[route.status] ?? _statusConfig['pending']!;
    final statusLabel = config.$1;
    final statusColor = config.$2;
    final progress = route.total > 0 ? (route.completed / route.total).clamp(0.0, 1.0) : 0.0;

    return SizedBox(
      width: 340,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(route.name,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(statusLabel,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor)),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Info
              _infoRow(
                  Icons.person,
                  'Chofer: ${route.driver.isEmpty ? 'Sin asignar' : route.driver}',
                  route.driver.isEmpty ? const Color(0xFFF59E0B) : null),
              const SizedBox(height: 8),
              _infoRow(Icons.inventory_2,
                  'Entregas: ${route.completed} / ${route.total}', null),
              const SizedBox(height: 18),

              // Progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Progreso',
                      style: TextStyle(fontSize: 13, color: Colors.black54)),
                  Text('${(progress * 100).round()}%',
                      style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation(statusColor),
                ),
              ),
              const SizedBox(height: 20),

              // Actions
              Row(
                children: [
                  if (route.status == 'pending')
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            await state.updateRouteStatus(route.id, 'in_progress');
                            if (context.mounted) ToastHelper.show(context, 'Ruta iniciada', type: ToastType.success);
                          } catch (e) {
                            if (context.mounted) ToastHelper.show(context, 'Error: $e', type: ToastType.error);
                          }
                        },
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Iniciar'),
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12)),
                      ),
                    )
                  else if (route.status == 'in_progress') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            await state.updateRouteStatus(route.id, 'completed');
                            if (context.mounted) ToastHelper.show(context, 'Ruta completada ✅', type: ToastType.success);
                          } catch (e) {
                            if (context.mounted) ToastHelper.show(context, 'Error: $e', type: ToastType.error);
                          }
                        },
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Completar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        if (route.completed < route.total) {
                          try {
                            await state.advanceRoute(route.id);
                            if (context.mounted) ToastHelper.show(context, 'Entrega registrada', type: ToastType.success);
                          } catch (e) {
                            if (context.mounted) ToastHelper.show(context, 'Error: $e', type: ToastType.error);
                          }
                        } else {
                          ToastHelper.show(context, 'Todas las entregas completadas', type: ToastType.warning);
                        }
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('+1'),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 12)),
                    ),
                  ] else
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.done_all, size: 18),
                        label: const Text('Finalizada'),
                        style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12)),
                      ),
                    ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => _showRouteDialog(context, state, existing: route),
                    icon: const Icon(Icons.edit, size: 18, color: Colors.black45),
                    tooltip: 'Editar',
                  ),
                  IconButton(
                    onPressed: () => _confirmDelete(context, state, route.id),
                    icon: Icon(Icons.delete,
                        size: 18, color: const Color(0xFFEF4444).withOpacity(0.7)),
                    tooltip: 'Eliminar',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppState state, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de eliminar esta ruta permanentemente?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await state.deleteRoute(id);
                if (context.mounted) ToastHelper.show(context, 'Ruta eliminada', type: ToastType.info);
              } catch (e) {
                if (context.mounted) ToastHelper.show(context, 'Error al eliminar', type: ToastType.error);
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, Color? highlightColor) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: TextStyle(
                  fontSize: 14, color: highlightColor ?? Colors.black54)),
        ),
      ],
    );
  }

  void _showRouteDialog(BuildContext context, AppState state, {DeliveryRoute? existing}) {
    showDialog(
      context: context,
      builder: (ctx) => RouteFormDialog(state: state, existing: existing),
    );
  }
}

// ==========================================
// 💡 WIDGET SEPARADO PARA EL FORMULARIO
// ==========================================
class RouteFormDialog extends StatefulWidget {
  final AppState state;
  final DeliveryRoute? existing;

  const RouteFormDialog({super.key, required this.state, this.existing});

  @override
  State<RouteFormDialog> createState() => _RouteFormDialogState();
}

class _RouteFormDialogState extends State<RouteFormDialog> {
  late TextEditingController nameCtrl;
  late TextEditingController driverCtrl;
  late TextEditingController totalCtrl;
  late TextEditingController completedCtrl;
  late String status;
  late List<String> assignedClients;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    driverCtrl = TextEditingController(text: widget.existing?.driver ?? '');
    totalCtrl = TextEditingController(text: widget.existing?.total.toString() ?? '');
    completedCtrl = TextEditingController(text: widget.existing?.completed.toString() ?? '0');
    status = widget.existing?.status ?? 'pending';
    assignedClients = List.from(widget.existing?.clientIds ?? []);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    driverCtrl.dispose();
    totalCtrl.dispose();
    completedCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveRoute() async {
    if (nameCtrl.text.trim().isEmpty || totalCtrl.text.isEmpty) {
      ToastHelper.show(context, 'Completa nombre y total', type: ToastType.error);
      return;
    }

    setState(() => isSaving = true);

    try {
      final route = DeliveryRoute(
        id: widget.existing?.id ?? '',
        name: nameCtrl.text.trim(),
        driver: driverCtrl.text.trim(),
        status: status,
        completed: int.tryParse(completedCtrl.text) ?? 0,
        total: int.tryParse(totalCtrl.text) ?? 0,
        clientIds: assignedClients,
      );

      if (widget.existing != null) {
        await widget.state.updateRoute(widget.existing!.id, route);
        if (mounted) ToastHelper.show(context, 'Ruta actualizada', type: ToastType.success);
      } else {
        await widget.state.addRoute(route);
        if (mounted) ToastHelper.show(context, 'Ruta creada', type: ToastType.success);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ToastHelper.show(context, 'Error al guardar: $e', type: ToastType.error);
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return AlertDialog(
      title: Text(isEdit ? '✏️ Editar Ruta' : '➕ Nueva Ruta',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre de la Ruta'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: driverCtrl,
                decoration: const InputDecoration(labelText: 'Chofer Asignado'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: totalCtrl,
                decoration: const InputDecoration(labelText: 'Total de Entregas'),
                keyboardType: TextInputType.number,
              ),
              if (isEdit) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: completedCtrl,
                  decoration: const InputDecoration(labelText: 'Entregas Completadas'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('Pendiente')),
                    DropdownMenuItem(value: 'in_progress', child: Text('En progreso')),
                    DropdownMenuItem(value: 'completed', child: Text('Completada')),
                  ],
                  onChanged: (v) => setState(() => status = v ?? 'pending'),
                  dropdownColor: Colors.white,
                ),
              ],
              const SizedBox(height: 16),
              const Text('Clientes Asignados (Geolocalizados)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: widget.state.clients.isEmpty
                    ? const Center(child: Text('No hay clientes registrados', style: TextStyle(color: Colors.black54)))
                    : ListView.builder(
                        itemCount: widget.state.clients.length,
                        itemBuilder: (c, i) {
                          final client = widget.state.clients[i];
                          final isAssigned = assignedClients.contains(client.id);
                          return CheckboxListTile(
                            title: Text(client.name, style: const TextStyle(fontSize: 13)),
                            subtitle: Text('ID: ${client.id}', style: const TextStyle(fontSize: 10)),
                            value: isAssigned,
                            dense: true,
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  assignedClients.add(client.id);
                                } else {
                                  assignedClients.remove(client.id);
                                }
                                totalCtrl.text = assignedClients.length.toString();
                              });
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: isSaving ? null : _saveRoute,
          icon: isSaving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(isEdit ? Icons.save : Icons.add_circle, size: 18),
          label: Text(isEdit ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}