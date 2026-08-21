import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/vehicle.dart';

class VehicleFormDialog extends StatefulWidget {
  const VehicleFormDialog({super.key, this.vehicle});

  final Vehicle? vehicle;

  static Future<Vehicle?> show(BuildContext context, {Vehicle? vehicle}) {
    return showDialog<Vehicle>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => VehicleFormDialog(vehicle: vehicle),
    );
  }

  @override
  State<VehicleFormDialog> createState() => _VehicleFormDialogState();
}

class _VehicleFormDialogState extends State<VehicleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _negocioCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _marcaCtrl;
  late final TextEditingController _modeloCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _numeroPlacaCtrl;
  late final TextEditingController _kilometrajeActualCtrl;
  late final TextEditingController _kmAplicaServicioCtrl;
  late final TextEditingController _mesesAplicaServicioCtrl;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _negocioCtrl = TextEditingController(text: v?.negocio ?? '');
    _descripcionCtrl = TextEditingController(text: v?.descripcion ?? '');
    _marcaCtrl = TextEditingController(text: v?.marca ?? '');
    _modeloCtrl = TextEditingController(text: v?.modelo ?? '');
    _yearCtrl = TextEditingController(text: v?.year.toString() ?? '');
    _numeroPlacaCtrl = TextEditingController(text: v?.numeroPlaca ?? '');
    _kilometrajeActualCtrl = TextEditingController(text: v?.kilometrajeActual.toString() ?? '');
    _kmAplicaServicioCtrl = TextEditingController(text: v?.kmAplicaServicio.toString() ?? '');
    _mesesAplicaServicioCtrl = TextEditingController(text: v?.mesesAplicaServicio.toString() ?? '');
  }

  @override
  void dispose() {
    _negocioCtrl.dispose();
    _descripcionCtrl.dispose();
    _marcaCtrl.dispose();
    _modeloCtrl.dispose();
    _yearCtrl.dispose();
    _numeroPlacaCtrl.dispose();
    _kilometrajeActualCtrl.dispose();
    _kmAplicaServicioCtrl.dispose();
    _mesesAplicaServicioCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    
    final result = Vehicle(
      id: widget.vehicle?.id ?? '',
      negocio: _negocioCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      marca: _marcaCtrl.text.trim(),
      modelo: _modeloCtrl.text.trim(),
      year: int.tryParse(_yearCtrl.text) ?? 2000,
      numeroPlaca: _numeroPlacaCtrl.text.trim(),
      kilometrajeActual: double.tryParse(_kilometrajeActualCtrl.text) ?? 0,
      kmAplicaServicio: double.tryParse(_kmAplicaServicioCtrl.text) ?? 0,
      mesesAplicaServicio: int.tryParse(_mesesAplicaServicioCtrl.text) ?? 0,
      ultServicio: widget.vehicle?.ultServicio,
      sigServicio: widget.vehicle?.sigServicio,
      sigKm: widget.vehicle?.sigKm,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.vehicle != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'Editar Vehículo' : 'Nuevo Vehículo',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  
                  // Form Fields
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _negocioCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Negocio / Sucursal',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _descripcionCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _marcaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Marca',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _modeloCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Modelo',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _yearCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Año',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _numeroPlacaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Número Placa',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _kilometrajeActualCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Kilometraje Actual',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _kmAplicaServicioCtrl,
                          decoration: const InputDecoration(
                            labelText: 'A cuantos KM aplica servicio',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _mesesAplicaServicioCtrl,
                          decoration: const InputDecoration(
                            labelText: 'A cuantos MESES aplica servicio',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                        child: const Text('Guardar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
