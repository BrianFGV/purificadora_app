import 'package:flutter/material.dart';

// --- Modelos de Datos Simulados ---
class BranchTransfer {
  final String id;
  final String fromBranch;
  final String toBranch;
  final String itemName;
  final int quantity;
  final DateTime date;
  final String status; // 'En Tránsito', 'Completado'

  BranchTransfer({
    required this.id,
    required this.fromBranch,
    required this.toBranch,
    required this.itemName,
    required this.quantity,
    required this.date,
    required this.status,
  });
}

class BranchTransfersScreen extends StatefulWidget {
  const BranchTransfersScreen({super.key});

  @override
  State<BranchTransfersScreen> createState() => _BranchTransfersScreenState();
}

class _BranchTransfersScreenState extends State<BranchTransfersScreen> {
  // Lista simulada de traspasos históricos
  final List<BranchTransfer> _transfers = [
    BranchTransfer(id: 'TR-001', fromBranch: 'Matriz (Centro)', toBranch: 'Sucursal Norte', itemName: 'Garrafones de Agua 20L', quantity: 150, date: DateTime.now().subtract(const Duration(days: 1)), status: 'Completado'),
    BranchTransfer(id: 'TR-002', fromBranch: 'Bodega Principal', toBranch: 'Matriz (Centro)', itemName: 'Tapas de Garrafón (Caja)', quantity: 2, date: DateTime.now(), status: 'En Tránsito'),
    BranchTransfer(id: 'TR-003', fromBranch: 'Sucursal Sur', toBranch: 'Sucursal Norte', itemName: 'Sellos Termoencogibles (Millar)', quantity: 5, date: DateTime.now().subtract(const Duration(days: 3)), status: 'Completado'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Hereda el fondo del Dashboard
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildQuickTransferCard(),
            const SizedBox(height: 24),
            _buildTransfersHistoryTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Traspasos entre Sucursales',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        SizedBox(height: 4),
        Text(
          'Mueve inventario, materia prima o activos de una ubicación a otra',
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }

  // Tarjeta interactiva para crear un nuevo traspaso
  Widget _buildQuickTransferCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2B528A).withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.swap_horiz_rounded, color: Color(0xFF2B528A)),
              SizedBox(width: 8),
              Text(
                'Nuevo Traspaso',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  SizedBox(
                    width: isMobile ? constraints.maxWidth : (constraints.maxWidth / 2) - 8,
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Sucursal Origen',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      items: ['Matriz (Centro)', 'Bodega Principal', 'Sucursal Norte', 'Sucursal Sur']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) {},
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? constraints.maxWidth : (constraints.maxWidth / 2) - 8,
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Sucursal Destino',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      items: ['Matriz (Centro)', 'Bodega Principal', 'Sucursal Norte', 'Sucursal Sur']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) {},
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? constraints.maxWidth : (constraints.maxWidth / 3) - 11,
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Producto / Insumo',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      items: ['Garrafones de Agua 20L', 'Tapas de Garrafón (Caja)', 'Sellos Termoencogibles']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) {},
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? constraints.maxWidth : (constraints.maxWidth / 3) - 11,
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: 'Cantidad',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? constraints.maxWidth : (constraints.maxWidth / 3) - 11,
                    height: 56, // Altura igual al TextField
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2B528A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Traspaso registrado correctamente')),
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Generar Traspaso', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // Tabla de historial de traspasos
  Widget _buildTransfersHistoryTable() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historial de Movimientos',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Exportar CSV'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF2B528A)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(Colors.grey.withOpacity(0.05)),
                columns: const [
                  DataColumn(label: Text('Folio', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Origen', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Destino', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Producto/Insumo', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Cant.', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Fecha', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Estatus', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Acciones', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: _transfers.map((transfer) {
                  return DataRow(
                    cells: [
                      DataCell(Text(transfer.id, style: const TextStyle(fontWeight: FontWeight.w500))),
                      DataCell(Text(transfer.fromBranch, style: const TextStyle(color: Colors.black87))),
                      DataCell(Text(transfer.toBranch, style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text(transfer.itemName)),
                      DataCell(Text(transfer.quantity.toString())),
                      DataCell(Text('${transfer.date.day}/${transfer.date.month}/${transfer.date.year}')),
                      DataCell(_buildStatusBadge(transfer.status)),
                      DataCell(
                        transfer.status == 'En Tránsito'
                            ? TextButton(
                                onPressed: () {
                                  setState(() {
                                    // Simulamos la recepción
                                    int index = _transfers.indexOf(transfer);
                                    _transfers[index] = BranchTransfer(
                                      id: transfer.id,
                                      fromBranch: transfer.fromBranch,
                                      toBranch: transfer.toBranch,
                                      itemName: transfer.itemName,
                                      quantity: transfer.quantity,
                                      date: transfer.date,
                                      status: 'Completado',
                                    );
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Mercancía recibida en destino')),
                                  );
                                },
                                style: TextButton.styleFrom(foregroundColor: Colors.green),
                                child: const Text('Recibir'),
                              )
                            : const Icon(Icons.check, color: Colors.green),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    bool isCompleted = status == 'Completado';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isCompleted ? Colors.green[700] : Colors.orange[800],
        ),
      ),
    );
  }
}