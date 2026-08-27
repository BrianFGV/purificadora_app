import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/toast_helper.dart';

class ProductionScreen extends StatelessWidget {
  const ProductionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final records = state.production;

        return RefreshIndicator(
          onRefresh: () async {
            await state.fetchProduction(); // Recarga los datos de Supabase
          },
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Bitácora de Producción',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87)),
                        const SizedBox(height: 4),
                        Text('${records.length} registros en la bitácora',
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black54)),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showFormDialog(context, state),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nuevo Registro'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stats (Responsive usando Wrap para evitar overflow en móviles)
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  SizedBox(
                    width: _getCardWidth(context),
                    child: StatCard(
                      icon: Icons.water_drop,
                      value: records.isNotEmpty
                          ? records.first.liters.toStringAsFixed(0)
                          : '0',
                      label: 'Última producción (L)',
                      color: const Color(0xFF26C6DA),
                    ),
                  ),
                  SizedBox(
                    width: _getCardWidth(context),
                    child: StatCard(
                      icon: Icons.science,
                      value: records.isNotEmpty
                          ? '${records.first.chlorine}'
                          : '—',
                      label: 'Cloro residual (ppm)',
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  SizedBox(
                    width: _getCardWidth(context),
                    child: StatCard(
                      icon: Icons.analytics,
                      value: state.totalLitersProduced.toStringAsFixed(0),
                      label: 'Total producidos',
                      color: const Color(0xFF3B82F6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Loading State o Tabla
              if (state.isLoading)
                const Center(child: CircularProgressIndicator())
              else
                // ... código anterior (Header y Stats) ...

// Loading State o Tabla
if (state.isLoading)
  const Padding(
    padding: EdgeInsets.all(48.0),
    child: Center(child: CircularProgressIndicator(color: Color(0xFF2B528A))),
  )
else
  GlassCard(
    child: records.isNotEmpty
        ? SizedBox(
            width: double.infinity, // Toma todo el ancho disponible
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, // Permite deslizar si no cabe en pantalla
              child: DataTable(
                columnSpacing: 24, // Espacio entre columnas
                headingRowHeight: 48,
                dataRowMinHeight: 56,
                dataRowMaxHeight: 56,
                headingTextStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.black54,
                  letterSpacing: 0.8,
                ),
                dataTextStyle: const TextStyle(
                  fontSize: 14, 
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                // ==========================================
                // 1. DEFINICIÓN DE COLUMNAS
                // ==========================================
                columns: const [
                  DataColumn(label: Text('FECHA Y HORA')),
                  DataColumn(label: Text('LITROS')),
                  DataColumn(label: Text('GARRAFONES')), // Nueva columna
                  DataColumn(label: Text('CLORO RESIDUAL')),
                  DataColumn(label: Text('FILTROS')),
                  DataColumn(label: Text('ENCARGADO')),
                  DataColumn(label: Text('ACCIONES')),
                ],
                // ==========================================
                // 2. CREACIÓN DE FILAS (RECORDS)
                // ==========================================
                rows: records.map((r) {
                  // Formatear la fecha para que sea legible (Ej: 24-Ago-2026 14:30)
                  final dateStr = '${r.date.day.toString().padLeft(2, '0')}-'
                      '${_monthName(r.date.month)}-${r.date.year}  '
                      '${r.date.hour.toString().padLeft(2, '0')}:${r.date.minute.toString().padLeft(2, '0')}';
                      
                  return DataRow(
                    cells: [
                      // Celda 1: Fecha
                      DataCell(Text(dateStr)),
                      
                      // Celda 2: Litros
                      DataCell(Text(
                        '${r.liters.toStringAsFixed(0)} L',
                        style: const TextStyle(
                          color: Color(0xFF2B528A),
                          fontWeight: FontWeight.bold,
                        ),
                      )),

                      // Celda 3: Garrafones (Nueva)
                      DataCell(Text(
                        '${r.garrafones}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      )),
                      
                      // Celda 4: Cloro (Usando tu Widget de color)
                      DataCell(_chlorineBadge(r.chlorine)),
                      
                      // Celda 5: Filtros lavados (Icono)
                      DataCell(
                        Row(
                          children: [
                            Icon(
                              r.filtersWashed ? Icons.check_circle : Icons.cancel,
                              color: r.filtersWashed 
                                  ? const Color(0xFF10B981) 
                                  : const Color(0xFFEF4444),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              r.filtersWashed ? 'Lavados' : 'Pendiente',
                              style: TextStyle(
                                fontSize: 12,
                                color: r.filtersWashed 
                                    ? const Color(0xFF10B981) 
                                    : const Color(0xFFEF4444),
                              ),
                            )
                          ],
                        )
                      ),
                      
                      // Celda 6: Encargado
                      DataCell(Text(r.operator.toUpperCase())),
                      
                      // Celda 7: Acciones (Editar / Borrar)
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note, size: 22),
                            color: const Color(0xFF2B528A),
                            splashRadius: 20,
                            onPressed: () => _showFormDialog(context, state, existing: r),
                            tooltip: 'Editar registro',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 22),
                            color: const Color(0xFFEF4444).withValues(alpha: 0.8),
                            splashRadius: 20,
                            onPressed: () => _confirmDelete(context, state, r.id),
                            tooltip: 'Eliminar registro',
                          ),
                        ],
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
          )
        // Estado vacío (Si no hay datos en Supabase)
        : const Padding(
            padding: EdgeInsets.symmetric(vertical: 64, horizontal: 24),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: Colors.black12),
                  SizedBox(height: 16),
                  Text('Aún no hay registros en la base de datos',
                      style: TextStyle(color: Colors.black54, fontSize: 16, fontWeight: FontWeight.w500)),
                  SizedBox(height: 8),
                  Text('Haz clic en "Nuevo Registro" para comenzar',
                      style: TextStyle(color: Colors.black38, fontSize: 13)),
                ],
              ),
            ),
          ),
  ),

// ... resto de tu código ...
            ],
          ),
        ));
      },
    );
  }

  // Método para hacer las tarjetas responsivas
  double _getCardWidth(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width > 800) return (width - 48 - 28) / 3; // 3 columnas en desktop
    if (width > 500) return (width - 48 - 14) / 2; // 2 columnas en tablet
    return width - 48; // 1 columna en móvil
  }

  Widget _chlorineBadge(double value) {
    Color color = value <= 0.5
        ? const Color(0xFF10B981)
        : value <= 1.0
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('$value ppm',
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  String _monthName(int month) {
    const names = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return names[month - 1];
  }

  void _confirmDelete(BuildContext context, AppState state, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de eliminar este registro?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // CORRECCIÓN: Agregado 'await'
              await state.deleteProduction(id);
              if (context.mounted) {
                ToastHelper.show(context, 'Registro eliminado',
                    type: ToastType.info);
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showFormDialog(BuildContext context, AppState state,
      {ProductionRecord? existing}) {
    showDialog(
      context: context,
      builder: (ctx) => ProductionFormDialog(state: state, existing: existing),
    );
  }
}

// ==========================================
// 💡 WIDGET SEPARADO PARA EL FORMULARIO
// ==========================================
class ProductionFormDialog extends StatefulWidget {
  final AppState state;
  final ProductionRecord? existing;

  const ProductionFormDialog({super.key, required this.state, this.existing});

  @override
  State<ProductionFormDialog> createState() => _ProductionFormDialogState();
}

class _ProductionFormDialogState extends State<ProductionFormDialog> {
  late TextEditingController litersCtrl;
  late TextEditingController chlorineCtrl;
  late TextEditingController operatorCtrl;
  late TextEditingController garrafonesCtrl;
  late bool filtersWashed;
  late DateTime selectedDate;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    litersCtrl = TextEditingController(
        text: widget.existing?.liters.toStringAsFixed(0) ?? '');
    chlorineCtrl = TextEditingController(
        text: widget.existing?.chlorine.toString() ?? '');
    operatorCtrl =
        TextEditingController(text: widget.existing?.operator ?? '');
    garrafonesCtrl = TextEditingController(text: '0');
    filtersWashed = widget.existing?.filtersWashed ?? false;
    selectedDate = widget.existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    litersCtrl.dispose();
    chlorineCtrl.dispose();
    operatorCtrl.dispose();
    garrafonesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (litersCtrl.text.isEmpty ||
        chlorineCtrl.text.isEmpty ||
        operatorCtrl.text.trim().isEmpty) {
      ToastHelper.show(context, 'Completa todos los campos',
          type: ToastType.error);
      return;
    }

    setState(() => isSaving = true);

    try {
      final record = ProductionRecord(
        id: widget.existing?.id ?? '', 
        date: selectedDate,
        liters: double.tryParse(litersCtrl.text) ?? 0,
        chlorine: double.tryParse(chlorineCtrl.text) ?? 0,
        filtersWashed: filtersWashed,
        operator: operatorCtrl.text.trim(),
      );

      if (widget.existing != null) {
        // CORRECCIÓN: Agregado 'await'
        await widget.state.updateProduction(widget.existing!.id, record);
        if (mounted) {
          ToastHelper.show(context, 'Registro actualizado',
              type: ToastType.success);
        }
      } else {
        int garrafones = int.tryParse(garrafonesCtrl.text) ?? 0;
        // CORRECCIÓN: Agregado 'await'
        await widget.state.addProduction(record, garrafones);
        if (mounted) {
          ToastHelper.show(context,
              'Registro agregado. Insumos descontados: $garrafones',
              type: ToastType.success);
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ToastHelper.show(context, 'Error al guardar: $e',
            type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? '✏️ Editar Registro' : '➕ Nuevo Registro',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // CORRECCIÓN: Restaurado el DatePicker que estaba comentado
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today, size: 20),
                title: Text(
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year} '
                  '${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}',
                ),
                trailing: TextButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      if (!context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(selectedDate),
                      );
                      setState(() {
                        selectedDate = DateTime(
                          date.year, date.month, date.day,
                          time?.hour ?? selectedDate.hour,
                          time?.minute ?? selectedDate.minute,
                        );
                      });
                    }
                  },
                  child: const Text('Cambiar'),
                ),
              ),
              const SizedBox(height: 12),
              
              TextField(
                controller: litersCtrl,
                decoration: const InputDecoration(labelText: 'Litros Producidos'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: chlorineCtrl,
                decoration: const InputDecoration(labelText: 'Cloro Residual (ppm)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              if (!isEdit)
                TextField(
                  controller: garrafonesCtrl,
                  decoration: const InputDecoration(labelText: 'Garrafones (Descuenta Insumos)'),
                  keyboardType: TextInputType.number,
                ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Filtros lavados'),
                value: filtersWashed,
                onChanged: (v) => setState(() => filtersWashed = v ?? false),
              ),
              TextField(
                controller: operatorCtrl,
                decoration: const InputDecoration(labelText: 'Encargado'),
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
          onPressed: isSaving ? null : _saveRecord,
          icon: isSaving 
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(isEdit ? Icons.save : Icons.add_circle, size: 18),
          label: Text(isEdit ? 'Guardar' : 'Agregar'),
        ),
      ],
    );
  }
}