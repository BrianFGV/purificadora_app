import 'package:flutter/material.dart';

// --- Modelo de Datos Simulado ---
class AssetLoan {
  final String id;
  final String clientName;
  final String assetName;
  final int quantity;
  final DateTime date;
  bool isReturned;

  AssetLoan({
    required this.id,
    required this.clientName,
    required this.assetName,
    required this.quantity,
    required this.date,
    this.isReturned = false,
  });
}

class AssetLoansScreen extends StatefulWidget {
  const AssetLoansScreen({super.key});

  @override
  State<AssetLoansScreen> createState() => _AssetLoansScreenState();
}

class _AssetLoansScreenState extends State<AssetLoansScreen> {
  // Lista simulada de préstamos
  final List<AssetLoan> _loans = [
    AssetLoan(id: 'PR-001', clientName: 'Abarrotes Doña Mary', assetName: 'Rack 10 Garrafones', quantity: 1, date: DateTime.now().subtract(const Duration(days: 5))),
    AssetLoan(id: 'PR-002', clientName: 'Repartidor Externo (Juan)', assetName: 'Garrafones Vacíos', quantity: 50, date: DateTime.now().subtract(const Duration(days: 2))),
    AssetLoan(id: 'PR-003', clientName: 'Gimnasio FitCenter', assetName: 'Dispensador Frío/Caliente', quantity: 2, date: DateTime.now().subtract(const Duration(days: 10)), isReturned: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Hereda el fondo gris del MainDashboard
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSummaryCards(),
            const SizedBox(height: 24),
            _buildLoansTable(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewLoanDialog,
        backgroundColor: const Color(0xFF2B528A),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nuevo Préstamo', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Control de Consignaciones',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 4),
            Text(
              'Gestiona los activos prestados a clientes y repartidores',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: Colors.black54, size: 20),
              const SizedBox(width: 8),
              SizedBox(
                width: 150,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar folio o cliente...',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontSize: 14),
                  onChanged: (value) {
                    // Implementar lógica de búsqueda
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final activeLoans = _loans.where((l) => !l.isReturned).length;
    final totalItemsLent = _loans.where((l) => !l.isReturned).fold(0, (sum, item) => sum + item.quantity);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildCard('Préstamos Activos', activeLoans.toString(), Icons.handshake_outlined, isMobile ? constraints.maxWidth : 240),
            _buildCard('Artículos en Calle', totalItemsLent.toString(), Icons.inventory_2_outlined, isMobile ? constraints.maxWidth : 240),
            _buildCard('Alertas', '0', Icons.warning_amber_rounded, isMobile ? constraints.maxWidth : 240, isAlert: true),
          ],
        );
      },
    );
  }

  Widget _buildCard(String title, String value, IconData icon, double width, {bool isAlert = false}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAlert ? Colors.red.withOpacity(0.1) : const Color(0xFF2B528A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isAlert ? Colors.red : const Color(0xFF2B528A), size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoansTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(Colors.grey.withOpacity(0.05)),
            columns: const [
              DataColumn(label: Text('Folio', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Cliente / Repartidor', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Activo Prestado', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Cantidad', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Fecha', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Estatus', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Acciones', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: _loans.map((loan) {
              return DataRow(
                cells: [
                  DataCell(Text(loan.id, style: const TextStyle(fontWeight: FontWeight.w500))),
                  DataCell(Text(loan.clientName)),
                  DataCell(Text(loan.assetName)),
                  DataCell(Text(loan.quantity.toString())),
                  DataCell(Text('${loan.date.day}/${loan.date.month}/${loan.date.year}')),
                  DataCell(_buildStatusBadge(loan.isReturned)),
                  DataCell(
                    loan.isReturned
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : TextButton.icon(
                            onPressed: () {
                              setState(() {
                                loan.isReturned = true;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${loan.assetName} marcado como devuelto')),
                              );
                            },
                            icon: const Icon(Icons.assignment_return, size: 16),
                            label: const Text('Devolver'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF0277BD),
                            ),
                          ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isReturned) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isReturned ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isReturned ? 'Devuelto' : 'En Consignación',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isReturned ? Colors.green[700] : Colors.orange[800],
        ),
      ),
    );
  }

  void _showNewLoanDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Registrar Nuevo Préstamo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: InputDecoration(labelText: 'Cliente o Repartidor', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Seleccionar Activo', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                items: ['Garrafones Vacíos', 'Rack 10 Garrafones', 'Stand Exhibidor', 'Dispensador Frío/Caliente']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {},
              ),
              const SizedBox(height: 16),
              TextField(decoration: InputDecoration(labelText: 'Cantidad', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2B528A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                // Aquí iría la lógica para guardar en Supabase
                Navigator.pop(context);
              },
              child: const Text('Guardar Préstamo', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}