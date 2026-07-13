import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final ApiService _api = ApiService();
  List<Ticket> _tickets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final resp = await _api.finalSales({
        'fechainicio': '${now.year}-${now.month.toString().padLeft(2, '0')}-01',
        'fechafin':
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
        'start': 0,
        'limit': 100,
      });

      if (resp.data is Map) {
        final data = resp.data['data'] ?? resp.data;
        if (data is List) {
          _tickets = data.map((e) => Ticket.fromJson(e)).toList();
        } else if (data is Map) {
          final items = data['items'] ?? data['tickets'] ?? [data];
          if (items is List) {
            _tickets = items.map((e) => Ticket.fromJson(e)).toList();
          }
        }
      }
    } catch (e) {
      debugPrint('Error cargando tickets: $e');
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _verDetalle(Ticket ticket) async {
    try {
      final resp = await _api.getDatosPersonalesTicket({
        'idticket': ticket.id ?? 0,
      });
      String detalle = '';
      if (resp.data is Map) {
        final data = resp.data['data'] ?? resp.data;
        detalle = data.toString();
      }

      if (mounted) {
        showModalBottomSheet(
          context: context,
          backgroundColor: const Color(0xFF1A1A2E),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (ctx) => Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Ticket #${ticket.numeroTicket ?? ticket.id ?? "--"}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Tipo', (ticket.tipo ?? 'mini').toUpperCase()),
                _buildDetailRow('Numeros', ticket.numeros ?? '--'),
                _buildDetailRow('Monto', '\$${ticket.monto?.toStringAsFixed(2) ?? "0.00"}'),
                _buildDetailRow('Fecha', ticket.fecha ?? '--'),
                _buildDetailRow('Estado', _parseEstado(ticket.estado)),
                if (ticket.nombreContacto != null)
                  _buildDetailRow('Contacto', ticket.nombreContacto!),
                if (ticket.telefonoContacto != null)
                  _buildDetailRow('Telefono', ticket.telefonoContacto!),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error obteniendo detalle: $e');
    }
  }

  String _parseEstado(String? estado) {
    if (estado == null) return 'Pendiente';
    final e = estado.toLowerCase();
    if (e.contains('ganad') || e.contains('win') || e == '1') return 'Ganador';
    if (e.contains('perdid') || e.contains('lose') || e == '2') return 'Perdedor';
    return 'Pendiente';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F0F23), Color(0xFF1A1A2E)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Mis Tickets',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadTickets,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
            : _tickets.isEmpty
                ? _buildEmpty()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _tickets.length,
                    itemBuilder: (context, index) {
                      return _buildTicketCard(_tickets[index]);
                    },
                  ),
      ),
    );
  }

  Widget _buildTicketCard(Ticket ticket) {
    final estado = _parseEstado(ticket.estado);
    final isWinner = estado == 'Ganador';
    final estadoColor = isWinner
        ? Colors.green
        : estado == 'Perdedor'
            ? Colors.red
            : Colors.orange;

    return GestureDetector(
      onTap: () => _verDetalle(ticket),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            // Icono tipo
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE94560).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.confirmation_number, color: Color(0xFFE94560)),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${ticket.numeroTicket ?? ticket.id ?? "--"}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: estadoColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          estado,
                          style: TextStyle(color: estadoColor, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ticket.numeros ?? "--"} | ${(ticket.tipo ?? "mini").toUpperCase()}',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                  ),
                ],
              ),
            ),
            // Monto
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${ticket.monto?.toStringAsFixed(2) ?? "0.00"}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  ticket.fecha ?? '',
                  style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.confirmation_number_outlined, color: Colors.white.withOpacity(0.2), size: 60),
          const SizedBox(height: 16),
          Text(
            'No tienes tickets todavia',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Haz tu primera jugada!',
            style: TextStyle(color: const Color(0xFFE94560).withOpacity(0.7), fontSize: 14),
          ),
        ],
      ),
    );
  }
}