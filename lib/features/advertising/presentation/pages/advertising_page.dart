import 'package:flutter/material.dart';
import '../../domain/entities/advertising.dart';
import '../../domain/repositories/advertising_repository.dart';
import '../widgets/advertising_form_dialog.dart';

class AdvertisingPage extends StatefulWidget {
  const AdvertisingPage({
    super.key,
    required this.repository,
  });

  final AdvertisingRepository repository;

  @override
  State<AdvertisingPage> createState() => _AdvertisingPageState();
}

class _AdvertisingPageState extends State<AdvertisingPage> {
  final _searchController = TextEditingController();
  String _query = '';
  List<Advertising> _ads = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAds();
  }

  Future<void> _loadAds() async {
    setState(() => _isLoading = true);
    try {
      final ads = await widget.repository.getAdvertisements();
      if (mounted) {
        setState(() {
          _ads = ads;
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
    final filtered = _filterAds(_ads);
    return RefreshIndicator(
      onRefresh: _loadAds,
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
                'Catálogo de Publicitarios',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2B528A),
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Administra la información de publicidad y anuncios.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: _openCreateDialog,
          icon: const Icon(Icons.add),
          label: const Text('Alta publicitario'),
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
                hintText: 'Buscar por nombre, sucursal o ubicación…',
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
            avatar: const Icon(Icons.campaign_outlined, size: 18),
            label: Text(
              _query.trim().isEmpty
                  ? '${_ads.length} publicitarios'
                  : '$visibleCount resultados',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<Advertising> ads) {
    if (_isLoading) {
      return const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (ads.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
          child: Column(
            children: [
              Icon(
                _query.isNotEmpty ? Icons.search_off : Icons.campaign_outlined,
                size: 48,
                color: Colors.black38,
              ),
              const SizedBox(height: 12),
              Text(
                _query.isNotEmpty
                    ? 'No encontramos publicitarios con ese criterio.'
                    : 'Aún no hay publicitarios registrados.',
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
            DataColumn(label: Text('SUCURSAL')),
            DataColumn(label: Text('NOMBRE')),
            DataColumn(label: Text('UBICACIÓN')),
            DataColumn(label: Text('TIPO')),
            DataColumn(label: Text('FECHA INS')),
            DataColumn(label: Text('SIG CAMBIO')),
            DataColumn(label: Text('STATUS')),
            DataColumn(label: Text('ACCIONES')),
          ],
          rows: ads.map((ad) {
            return DataRow(
              cells: [
                DataCell(Text(ad.id.length > 5 ? ad.id.substring(0, 5) : ad.id)),
                DataCell(Text(ad.sucursal)),
                DataCell(Text(ad.nombre)),
                DataCell(Text(ad.ubicacion)),
                DataCell(Text(ad.tipo)),
                DataCell(Text(ad.fechaIns?.toLocal().toString().split(' ')[0] ?? '-')),
                DataCell(Text(ad.sigCambio?.toLocal().toString().split(' ')[0] ?? '-')),
                DataCell(
                  Icon(
                    ad.status ? Icons.check_circle : Icons.cancel,
                    color: ad.status ? Colors.green : Colors.red,
                    size: 20,
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        onPressed: () => _openEditDialog(ad),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () => _confirmDelete(ad),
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

  List<Advertising> _filterAds(List<Advertising> ads) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return ads;
    return ads.where((c) {
      return c.nombre.toLowerCase().contains(q) ||
          c.sucursal.toLowerCase().contains(q) ||
          c.ubicacion.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> _openCreateDialog() async {
    final ad = await AdvertisingFormDialog.show(context);
    if (ad == null || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.createAdvertisement(ad);
    _loadAds();
  }

  Future<void> _openEditDialog(Advertising current) async {
    final ad = await AdvertisingFormDialog.show(context, advertising: current);
    if (ad == null || !mounted) return;
    setState(() => _isLoading = true);
    await widget.repository.updateAdvertisement(ad);
    _loadAds();
  }

  Future<void> _confirmDelete(Advertising ad) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar publicitario'),
        content: Text('¿Deseas eliminar "${ad.nombre}"?'),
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
    await widget.repository.deleteAdvertisement(ad.id);
    _loadAds();
  }
}
