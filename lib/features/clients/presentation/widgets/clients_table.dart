import 'package:flutter/material.dart';

import '../../domain/entities/client.dart';

class ClientsTable extends StatefulWidget {
  const ClientsTable({
    super.key,
    required this.clients,
    required this.onEdit,
    required this.onDelete,
    required this.actionsEnabled,
  });

  final List<Client> clients;
  final ValueChanged<Client> onEdit;
  final ValueChanged<Client> onDelete;
  final bool actionsEnabled;

  @override
  State<ClientsTable> createState() => _ClientsTableState();
}

class _ClientsTableState extends State<ClientsTable> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Scrollbar(
            controller: _scrollCtrl,
            thumbVisibility: true,
            trackVisibility: true,
            interactive: true,
            scrollbarOrientation: ScrollbarOrientation.bottom,
            thickness: 8,
            radius: const Radius.circular(8),
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columnSpacing: 24,
                  horizontalMargin: 20,
                  columns: const [
                    DataColumn(label: Text('ID')),
                    DataColumn(label: Text('Nombre')),
                    DataColumn(label: Text('Alias')),
                    DataColumn(label: Text('Teléfono')),
                    DataColumn(label: Text('Tipo')),
                    DataColumn(label: Text('Promo')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Acciones')),
                  ],
                  rows: widget.clients
                      .map((client) => _buildRow(context, client))
                      .toList(growable: false),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  DataRow _buildRow(BuildContext context, Client client) {
    final isEspecial = client.clientType == 'especial';

    return DataRow(
      cells: [
        // ID (primeros 8 chars)
        DataCell(
          Tooltip(
            message: client.id,
            child: Text(
              client.id.length > 8
                  ? '${client.id.substring(0, 8)}…'
                  : client.id,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.black45,
              ),
            ),
          ),
        ),
        // Nombre
        DataCell(
          SizedBox(
            width: 200,
            child: Text(
              client.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        // Alias
        DataCell(
          SizedBox(
            width: 140,
            child: Text(
              client.alias,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        // Teléfono
        DataCell(SelectableText(client.phone)),
        // Tipo cliente
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isEspecial
                  ? const Color(0xFF7C3AED).withValues(alpha: 0.12)
                  : const Color(0xFF0277BD).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isEspecial ? 'Especial' : 'Normal',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isEspecial
                    ? const Color(0xFF7C3AED)
                    : const Color(0xFF0277BD),
              ),
            ),
          ),
        ),
        // Promo
        DataCell(
          Icon(
            client.applyPromo ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 18,
            color:
                client.applyPromo ? const Color(0xFF16A34A) : Colors.black26,
          ),
        ),
        // Status activo
        DataCell(
          Icon(
            client.isActive ? Icons.check_circle : Icons.remove_circle_outline,
            size: 20,
            color:
                client.isActive ? const Color(0xFF16A34A) : Colors.redAccent,
          ),
        ),
        // Acciones
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Editar cliente',
                onPressed:
                    widget.actionsEnabled ? () => widget.onEdit(client) : null,
                icon: const Icon(Icons.edit_outlined),
                color: const Color(0xFF2B528A),
              ),
              IconButton(
                tooltip: 'Eliminar cliente',
                onPressed: widget.actionsEnabled
                    ? () => widget.onDelete(client)
                    : null,
                icon: const Icon(Icons.delete_outline),
                color: const Color(0xFFDC2626),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
