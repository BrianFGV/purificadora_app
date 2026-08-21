import 'package:flutter/material.dart';
import '../../domain/entities/advertising.dart';

class AdvertisingFormDialog extends StatefulWidget {
  const AdvertisingFormDialog({super.key, this.advertising});

  final Advertising? advertising;

  static Future<Advertising?> show(BuildContext context, {Advertising? advertising}) {
    return showDialog<Advertising>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AdvertisingFormDialog(advertising: advertising),
    );
  }

  @override
  State<AdvertisingFormDialog> createState() => _AdvertisingFormDialogState();
}

class _AdvertisingFormDialogState extends State<AdvertisingFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _sucursalCtrl;
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _ubicacionCtrl;
  late final TextEditingController _tipoCtrl;
  
  DateTime? _fechaIns;
  DateTime? _sigCambio;
  bool _status = true;

  @override
  void initState() {
    super.initState();
    final ad = widget.advertising;
    _sucursalCtrl = TextEditingController(text: ad?.sucursal ?? '');
    _nombreCtrl = TextEditingController(text: ad?.nombre ?? '');
    _ubicacionCtrl = TextEditingController(text: ad?.ubicacion ?? '');
    _tipoCtrl = TextEditingController(text: ad?.tipo ?? '');
    _fechaIns = ad?.fechaIns;
    _sigCambio = ad?.sigCambio;
    _status = ad?.status ?? true;
  }

  @override
  void dispose() {
    _sucursalCtrl.dispose();
    _nombreCtrl.dispose();
    _ubicacionCtrl.dispose();
    _tipoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isFechaIns) async {
    final current = isFechaIns ? _fechaIns : _sigCambio;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFechaIns) {
          _fechaIns = picked;
        } else {
          _sigCambio = picked;
        }
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    
    final result = Advertising(
      id: widget.advertising?.id ?? '',
      sucursal: _sucursalCtrl.text.trim(),
      nombre: _nombreCtrl.text.trim(),
      ubicacion: _ubicacionCtrl.text.trim(),
      tipo: _tipoCtrl.text.trim(),
      fechaIns: _fechaIns,
      sigCambio: _sigCambio,
      status: _status,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.advertising != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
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
                        isEdit ? 'Editar Publicitario' : 'Nuevo Publicitario',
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
                          controller: _sucursalCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Sucursal',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _nombreCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nombre',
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
                          controller: _ubicacionCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Ubicación',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v!.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _tipoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Tipo',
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
                        child: InkWell(
                          onTap: () => _pickDate(true),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Fecha Instalación',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(
                              _fechaIns != null 
                                ? _fechaIns!.toString().split(' ')[0] 
                                : 'Seleccionar fecha',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(false),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Sig. Cambio',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(
                              _sigCambio != null 
                                ? _sigCambio!.toString().split(' ')[0] 
                                : 'Seleccionar fecha',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Status Activo'),
                    value: _status,
                    onChanged: (v) => setState(() => _status = v),
                    contentPadding: EdgeInsets.zero,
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
