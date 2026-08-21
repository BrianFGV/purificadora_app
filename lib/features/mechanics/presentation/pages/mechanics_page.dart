import 'package:flutter/material.dart';
import '../../domain/entities/mechanic.dart';
import '../../domain/repositories/mechanic_repository.dart';
import '../widgets/mechanic_form_dialog.dart';

class MechanicsPage extends StatefulWidget {
  const MechanicsPage({
    super.key,
    required this.repository,
  });

  final MechanicRepository repository;

  @override
  State<MechanicsPage> createState() => _MechanicsPageState();
}

class _MechanicsPageState extends State<MechanicsPage> {
  final _searchController = TextEditingController();
  String _query = '';
  List<Mechanic> _mechanics = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.repository.getMechanics();
      if (mounted) {
        setState(() {
          _mechanics = data;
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
    final filtered = _filterData(_mechanics);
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
                'Catálogo de Talleres / Mecánicos',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2B528A),
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Administra la información de los talleres mecánicos para los vehículos.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _openCreateDialog,
          icon: const Icon(Icons.add),
          label: const Text('Alta mecánico'),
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
                hintText: 'Buscar por nombre o dirección…',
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
            avatar: const Icon(Icons.build_outlined, size: 18),
            label: Text(
              _query.trim().isEmpty
                  ? '${_mechanics.length} mecánicos'
                  : '$visibleCount resultados',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<Mechanic> data) {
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
                _query.isNotEmpty ? Icons.search_off : Icons.build_outlined,
                size: 48,
                color: Colors.black38,
              ),
              const SizedBox(height: 12),
              Text(
                _query.isNotEmpty
                    ? 'No encontramos mecánicos con ese criterio.'
                    : 'Aún no hay mecánicos registrados.',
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
            DataColumn(label: Text('NOMBRE')),
            DataColumn(label: Text('DIRECCIÓN')),
            DataColumn(label: Text('TELÉFONO')),
            DataColumn(label: Text('ACCIONES')),
          ],
          rows: data.map((m) {
            return DataRow(
              cells: [
                DataCell(Text(m.id.length > 5 ? m.id.substring(0, 5) : m.id)),
                DataCell(Text(m.nombre)),
                DataCell(Text(m.direccion)),
                DataCell(Text(m.telefono)),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        onPressed: () => _openEditDialog(m),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () => _confirmDelete(m),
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

  List<Mechanic> _filterData(List<Mechanic> data) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return data;
    return data.where((c) {
      return c.nombre.toLowerCase().contains(q) ||
          c.direccion.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> _openCreateDialog() async {
    final mechanic = await MechanicFormDialog.show(context);
    if (mechanic == null || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.createMechanic(mechanic);
    _loadData();
  }

  Future<void> _openEditDialog(Mechanic current) async {
    final mechanic = await MechanicFormDialog.show(context, mechanic: current);
    if (mechanic == null || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.updateMechanic(mechanic);
    _loadData();
  }

  Future<void> _confirmDelete(Mechanic mechanic) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar mecánico'),
        content: Text('¿Deseas eliminar a ${mechanic.nombre}?'),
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
    await widget.repository.deleteMechanic(mechanic.id);
    _loadData();
  }
}
