import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/client.dart';
import '../../domain/validation/client_validators.dart';

class ClientFormDialog extends StatefulWidget {
  const ClientFormDialog({super.key, this.client});

  final Client? client;

  static Future<Client?> show(BuildContext context, {Client? client}) {
    return showDialog<Client>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ClientFormDialog(client: client),
    );
  }

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();

  // Identificación
  late final TextEditingController _nameCtrl;
  late final TextEditingController _aliasCtrl;

  // Dirección
  late final TextEditingController _municipioCtrl;
  late final TextEditingController _coloniaCtrl;
  late final TextEditingController _calleCtrl;
  late final TextEditingController _cpCtrl;
  late final TextEditingController _numExtCtrl;
  late final TextEditingController _numIntCtrl;

  // Contacto
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;

  // Fiscal
  late final TextEditingController _rfcCtrl;
  String? _regimen;

  // Geo
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;

  // Clasificación
  String _clientType = 'normal';
  bool _applyPromo = false;
  bool _isActive = true;

  // Notas
  late final TextEditingController _commentsCtrl;

  bool _passwordVisible = false;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    final c = widget.client;
    _nameCtrl = TextEditingController(text: c?.name);
    _aliasCtrl = TextEditingController(text: c?.alias);
    _municipioCtrl = TextEditingController(text: c?.municipio);
    _coloniaCtrl = TextEditingController(text: c?.colonia);
    _calleCtrl = TextEditingController(text: c?.calle);
    _cpCtrl = TextEditingController(text: c?.cp);
    _numExtCtrl = TextEditingController(text: c?.numExt);
    _numIntCtrl = TextEditingController(text: c?.numInt);
    _phoneCtrl = TextEditingController(text: c?.phone);
    _emailCtrl = TextEditingController(text: c?.email);
    _passwordCtrl = TextEditingController(text: c?.password);
    _rfcCtrl = TextEditingController(text: c?.rfc);
    _latCtrl = TextEditingController(
      text: c != null && c.latitude != 0 ? c.latitude.toString() : '',
    );
    _lngCtrl = TextEditingController(
      text: c != null && c.longitude != 0 ? c.longitude.toString() : '',
    );
    _commentsCtrl = TextEditingController(text: c?.comments);
    _clientType = c?.clientType ?? 'normal';
    _applyPromo = c?.applyPromo ?? false;
    _isActive = c?.isActive ?? true;
    _regimen = (c?.regimen.isNotEmpty ?? false) ? c!.regimen : null;
  }

  @override
  void dispose() {
    for (final ctrl in [
      _nameCtrl, _aliasCtrl, _municipioCtrl, _coloniaCtrl, _calleCtrl,
      _cpCtrl, _numExtCtrl, _numIntCtrl, _phoneCtrl, _emailCtrl,
      _passwordCtrl, _rfcCtrl, _latCtrl, _lngCtrl, _commentsCtrl,
    ]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar cliente' : 'Nuevo cliente'),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Identificación ──────────────────────────────────
                _sectionTitle('Identificación'),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        maxLength: 200,
                        validator: ClientValidators.name,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _aliasCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Alias *',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        maxLength: 100,
                        validator: ClientValidators.alias,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // ── Dirección ───────────────────────────────────────
                _sectionTitle('Dirección'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _municipioCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Municipio',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        maxLength: 100,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _coloniaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Colonia',
                          prefixIcon: Icon(Icons.holiday_village_outlined),
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        maxLength: 100,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _calleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Calle',
                    prefixIcon: Icon(Icons.signpost_outlined),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 200,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: TextFormField(
                        controller: _cpCtrl,
                        decoration: const InputDecoration(labelText: 'CP'),
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        maxLength: 5,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: ClientValidators.cp,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _numExtCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Núm. Ext.'),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        maxLength: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _numIntCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Núm. Int.'),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        maxLength: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // ── Contacto ────────────────────────────────────────
                _sectionTitle('Contacto'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _phoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono *',
                          hintText: '6621234567',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        maxLength: 22,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9+() -]')),
                        ],
                        validator: ClientValidators.phone,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Correo',
                          hintText: 'usuario@ejemplo.com',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        maxLength: 200,
                        validator: ClientValidators.email,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordCtrl,
                  decoration: InputDecoration(
                    labelText: 'Contraseña (portal cliente)',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_passwordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () =>
                          setState(() => _passwordVisible = !_passwordVisible),
                    ),
                  ),
                  obscureText: !_passwordVisible,
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                ),
                const SizedBox(height: 4),

                // ── Datos fiscales ──────────────────────────────────
                _sectionTitle('Datos Fiscales'),
                Row(
                  children: [
                    SizedBox(
                      width: 180,
                      child: TextFormField(
                        controller: _rfcCtrl,
                        decoration: const InputDecoration(
                          labelText: 'RFC',
                          prefixIcon: Icon(Icons.receipt_long_outlined),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        maxLength: 13,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[A-Za-z0-9]')),
                          UpperCaseTextFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _regimen,
                        decoration: const InputDecoration(
                          labelText: 'Régimen fiscal',
                          prefixIcon: Icon(Icons.business_center_outlined),
                        ),
                        isExpanded: true,
                        hint: const Text('Seleccione un régimen'),
                        items: ClientValidators.regimenesFiscales
                            .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _regimen = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // ── Geolocalización ─────────────────────────────────
                _sectionTitle('Geolocalización'),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Latitud',
                          hintText: '29.0730',
                          prefixIcon: Icon(Icons.explore_outlined),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true, signed: true),
                        textInputAction: TextInputAction.next,
                        maxLength: 18,
                        validator: ClientValidators.latitude,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lngCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Longitud',
                          hintText: '-110.9559',
                          prefixIcon: Icon(Icons.explore_outlined),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true, signed: true),
                        textInputAction: TextInputAction.next,
                        maxLength: 18,
                        validator: ClientValidators.longitude,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // ── Clasificación ───────────────────────────────────
                _sectionTitle('Clasificación'),
                Wrap(
                  spacing: 32,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Tipo de cliente
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tipo de cliente',
                            style: TextStyle(
                                fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 6),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'normal',
                              label: Text('Normal'),
                              icon: Icon(Icons.person_outline, size: 16),
                            ),
                            ButtonSegment(
                              value: 'especial',
                              label: Text('Especial'),
                              icon: Icon(Icons.star_outline, size: 16),
                            ),
                          ],
                          selected: {_clientType},
                          onSelectionChanged: (s) =>
                              setState(() => _clientType = s.first),
                        ),
                      ],
                    ),
                    // Promoción
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('¿Aplica promoción?',
                            style: TextStyle(
                                fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 6),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                              value: true,
                              label: Text('Sí'),
                              icon:
                                  Icon(Icons.check_circle_outline, size: 16),
                            ),
                            ButtonSegment(
                              value: false,
                              label: Text('No'),
                              icon: Icon(Icons.cancel_outlined, size: 16),
                            ),
                          ],
                          selected: {_applyPromo},
                          onSelectionChanged: (s) =>
                              setState(() => _applyPromo = s.first),
                        ),
                      ],
                    ),
                    // Status activo
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: _isActive,
                          onChanged: (v) => setState(() => _isActive = v),
                        ),
                        const SizedBox(width: 8),
                        Text(_isActive ? 'Activo' : 'Inactivo'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // ── Comentarios ─────────────────────────────────────
                _sectionTitle('Comentarios / Ubicación'),
                TextFormField(
                  controller: _commentsCtrl,
                  decoration: const InputDecoration(
                    hintText:
                        'Ingresa información relacionada a la ubicación o reparto...',
                    alignLabelWithHint: true,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 1000,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: _submit,
          icon: Icon(_isEditing ? Icons.save_outlined : Icons.person_add),
          label: Text(_isEditing ? 'Guardar cambios' : 'Registrar'),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2B528A), Color(0xFF0277BD)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2B528A),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Divider(
              color: const Color(0xFF2B528A).withValues(alpha: 0.15),
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final current = widget.client;
    Navigator.of(context).pop(
      Client(
        id: current?.id ?? '',
        name: _nameCtrl.text.trim(),
        alias: _aliasCtrl.text.trim(),
        municipio: _municipioCtrl.text.trim(),
        colonia: _coloniaCtrl.text.trim(),
        calle: _calleCtrl.text.trim(),
        cp: _cpCtrl.text.trim(),
        numExt: _numExtCtrl.text.trim(),
        numInt: _numIntCtrl.text.trim(),
        phone: ClientValidators.normalizePhone(_phoneCtrl.text),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        rfc: _rfcCtrl.text.trim(),
        regimen: _regimen ?? '',
        latitude: double.tryParse(_latCtrl.text.trim()) ?? 0.0,
        longitude: double.tryParse(_lngCtrl.text.trim()) ?? 0.0,
        clientType: _clientType,
        applyPromo: _applyPromo,
        comments: _commentsCtrl.text.trim(),
        isActive: _isActive,
        createdAt: current?.createdAt,
        updatedAt: current?.updatedAt,
        deletedAt: current?.deletedAt,
      ),
    );
  }
}

/// Formatter para forzar mayúsculas (RFC)
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
