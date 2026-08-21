import 'package:flutter/material.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../widgets/vehicle_form_dialog.dart';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({
    super.key,
    required this.repository,
  });

  final VehicleRepository repository;

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  final _searchController = TextEditingController();
  String _query = '';
  List<Vehicle> _vehicles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.repository.getVehicles();
      if (mounted) {
        setState(() {
          _vehicles = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterData(_vehicles);
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(24),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          _buildSearchAndSummary(filtered.length),
          const SizedBox(height: 16),
          _buildContent(filtered),
        ],
      ),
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
                'Catálogo de Vehículos',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2B528A),
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Administra la flotilla de reparto y mantenimiento.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _openCreateDialog,
          icon: const Icon(Icons.add),
          label: const Text('Alta vehículo'),
        ),
      ],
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
                hintText: 'Buscar por marca, modelo o placa…',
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
            avatar: const Icon(Icons.local_shipping_outlined, size: 18),
            label: Text(
              _query.trim().isEmpty
                  ? '${_vehicles.length} vehículos'
                  : '$visibleCount resultados',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<Vehicle> data) {
    if (_isLoading) {
      return const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (data.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
          child: Column(
            children: [
              Icon(
                _query.isNotEmpty ? Icons.search_off : Icons.local_shipping_outlined,
                size: 48,
                color: Colors.black38,
              ),
              const SizedBox(height: 12),
              Text(
                _query.isNotEmpty
                    ? 'No encontramos vehículos con ese criterio.'
                    : 'Aún no hay vehículos registrados.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              if (_query.isEmpty) ...[
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _openCreateDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Registrar el primero'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('SUCURSAL/NEGOCIO')),
            DataColumn(label: Text('MARCA')),
            DataColumn(label: Text('MODELO')),
            DataColumn(label: Text('AÑO')),
            DataColumn(label: Text('KM ACTUAL')),
            DataColumn(label: Text('ULT SERVICIO')),
            DataColumn(label: Text('SIG SERVICIO')),
            DataColumn(label: Text('SIG KM')),
            DataColumn(label: Text('ACCIONES')),
          ],
          rows: data.map((v) {
            return DataRow(
              cells: [
                DataCell(Text(v.id.length > 5 ? v.id.substring(0, 5) : v.id)),
                DataCell(Text(v.negocio)),
                DataCell(Text(v.marca)),
                DataCell(Text(v.modelo)),
                DataCell(Text(v.year.toString())),
                DataCell(Text(v.kilometrajeActual.toStringAsFixed(0))),
                DataCell(Text(v.ultServicio?.toLocal().toString().split(' ')[0] ?? '-')),
                DataCell(Text(v.sigServicio?.toLocal().toString().split(' ')[0] ?? '-')),
                DataCell(Text(v.sigKm?.toStringAsFixed(0) ?? '-')),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        onPressed: () => _openEditDialog(v),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () => _confirmDelete(v),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  List<Vehicle> _filterData(List<Vehicle> data) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return data;
    return data.where((c) {
      return c.marca.toLowerCase().contains(q) ||
          c.modelo.toLowerCase().contains(q) ||
          c.numeroPlaca.toLowerCase().contains(q) ||
          c.negocio.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> _openCreateDialog() async {
    final vehicle = await VehicleFormDialog.show(context);
    if (vehicle == null || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.createVehicle(vehicle);
    _loadData();
  }

  Future<void> _openEditDialog(Vehicle current) async {
    final vehicle = await VehicleFormDialog.show(context, vehicle: current);
    if (vehicle == null || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.updateVehicle(vehicle);
    _loadData();
  }

  Future<void> _confirmDelete(Vehicle vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar vehículo'),
        content: Text('¿Deseas eliminar el vehículo ${vehicle.marca} ${vehicle.modelo}?'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.deleteVehicle(vehicle.id);
    _loadData();
  }
}
