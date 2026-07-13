import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final ApiService _api = ApiService();
  List<JugadaDiaria> _jugadas = [];
  bool _isLoading = true;
  int? _anioActivo;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    setState(() => _isLoading = true);
    try {
      final annoResp = await _api.getAnnoActivo();
      if (annoResp.data is Map) {
        final annoData = annoResp.data['data'] ?? annoResp.data;
        _anioActivo = annoData is Map
            ? int.tryParse(annoData['anno']?.toString() ?? '')
            : int.tryParse(annoResp.data['anno']?.toString() ?? '');
      }

      final resp = await _api.getJugadaDiaria({
        'anno': _anioActivo ?? DateTime.now().year.toString(),
        'start': 0,
        'limit': 100,
      });

      if (resp.data is Map) {
        final data = resp.data['data'] ?? resp.data;
        if (data is List) {
          _jugadas = data.map((e) => JugadaDiaria.fromJson(e)).toList();
        } else if (data is Map && data.isNotEmpty) {
          // Podría venir paginado
          final items = data['items'] ?? data['results'] ?? [data];
          if (items is List) {
            _jugadas = items.map((e) => JugadaDiaria.fromJson(e)).toList();
          }
        }
      }
    } catch (e) {
      debugPrint('Error cargando resultados: $e');
    }

    if (mounted) setState(() => _isLoading = false);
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
            'Resultados',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadResults,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
            : _jugadas.isEmpty
                ? _buildEmpty()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _jugadas.length,
                    itemBuilder: (context, index) {
                      final jugada = _jugadas[index];
                      return _buildResultCard(jugada, index);
                    },
                  ),
      ),
    );
  }

  Widget _buildResultCard(JugadaDiaria jugada, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: index == 0
            ? const Color(0xFFE94560).withOpacity(0.1)
            : Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: index == 0
              ? const Color(0xFFE94560).withOpacity(0.3)
              : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (index == 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE94560),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'ULTIMO',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                Text(
                  jugada.fecha ?? '--',
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildColumna('DIA', jugada.jugadaDia, Colors.orange),
                ),
                Container(
                  width: 1,
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.white.withOpacity(0.1),
                ),
                Expanded(
                  child: _buildColumna('NOCHE', jugada.jugadaNoche, const Color(0xFFBB86FC)),
                ),
              ],
            ),
          ],
        ),
    );
  }

  Widget _buildColumna(String label, String? valor, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          _formatJugada(valor),
          style: TextStyle(
            color: valor != null ? Colors.white : Colors.white24,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events_outlined, color: Colors.white.withOpacity(0.2), size: 60),
          const SizedBox(height: 16),
          Text(
            'No hay resultados disponibles',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 16),
          ),
        ],
      ),
    );
  }

  String _formatJugada(String? jugada) {
    if (jugada == null || jugada.isEmpty) return '--:--';
    if (jugada.length == 4 && !jugada.contains('-')) {
      return '${jugada.substring(0, 2)}-${jugada.substring(2)}';
    }
    return jugada;
  }
}