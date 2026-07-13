import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../widgets/number_selector.dart';
import '../../widgets/bet_type_selector.dart';

class BetScreen extends StatefulWidget {
  const BetScreen({super.key});

  @override
  State<BetScreen> createState() => _BetScreenState();
}

class _BetScreenState extends State<BetScreen> {
  final ApiService _api = ApiService();

  // Tipo de jugada: mini, grande, parlet
  String _tipoJugada = 'mini';
  final List<Map<String, String>> _tiposJugada = [
    {'id': 'mini', 'label': 'MINI', 'desc': '2 digitos'},
    {'id': 'grande', 'label': 'GRANDE', 'desc': '4 digitos'},
    {'id': 'parlet', 'label': 'PARLET', 'desc': 'Combinacion'},
  ];

  // Números seleccionados
  List<String> _numerosSeleccionados = [];
  final TextEditingController _montoController = TextEditingController(text: '1');
  final TextEditingController _parletFijoController = TextEditingController();

  // Datos de la API
  Rango? _rango;
  List<Parlet> _parletsDisponibles = [];
  List<MesProducto> _mesesDisponibles = [];
  int? _mesSeleccionado;
  bool _isLoading = false;
  bool _isLoadingData = true;
  String? _error;
  double? _montoDisponible;
  String? _ticketGenerado;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      // Cargar rangos
      final rangoResp = await _api.getRango();
      if (rangoResp.data is Map) {
        final data = rangoResp.data['data'] ?? rangoResp.data;
        _rango = Rango.fromJson(data);
      }

      // Cargar meses disponibles para jugadas
      final mesResp = await _api.getMesProductoListeroJugada({
        'idusuario': 0, // se actualiza con el del usuario logueado
        'start': 0,
        'limit': 100,
      });
      if (mesResp.data is Map) {
        final data = mesResp.data['data'] ?? mesResp.data;
        if (data is List) {
          _mesesDisponibles = data.map((e) => MesProducto.fromJson(e)).toList();
          if (_mesesDisponibles.isNotEmpty) {
            _mesSeleccionado = _mesesDisponibles.first.idMes;
          }
        }
      }
    } catch (e) {
      debugPrint('Error cargando datos de jugada: $e');
    }

    if (mounted) setState(() => _isLoadingData = false);
  }

  int get _maxNumber {
    if (_tipoJugada == 'mini') return _rango?.mini ?? 99;
    if (_tipoJugada == 'grande') return _rango?.grande ?? 9999;
    return 99; // parlet usa fijo
  }

  int get _digitCount {
    if (_tipoJugada == 'mini') return 2;
    if (_tipoJugada == 'grande') return 4;
    return 2;
  }

  void _onNumberSelected(String number) {
    setState(() {
      if (_tipoJugada == 'parlet') return; // parlet no usa selector de números
      if (_numerosSeleccionados.contains(number)) {
        _numerosSeleccionados.remove(number);
      } else {
        _numerosSeleccionados.add(number);
      }
    });
  }

  Future<void> _checkMontoDisponible() async {
    if (_numerosSeleccionados.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final resp = await _api.getMontoDisponible({
        'numeros': _numerosSeleccionados.join(','),
        'tipo': _tipoJugada,
        'idmes': _mesSeleccionado ?? 0,
      });
      if (resp.data is Map) {
        final data = resp.data['data'] ?? resp.data;
        _montoDisponible = (data['monto'] ?? data['disponible'] ?? 0).toDouble();
      }
    } catch (e) {
      _montoDisponible = null;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _hacerJugada() async {
    if (_numerosSeleccionados.isEmpty && _tipoJugada != 'parlet') {
      _showError('Selecciona al menos un numero');
      return;
    }
    if (double.tryParse(_montoController.text) == null ||
        (double.tryParse(_montoController.text) ?? 0) <= 0) {
      _showError('Ingresa un monto valido');
      return;
    }

    setState(() => _isLoading = true);
    _error = null;

    try {
      final jugadaData = {
        'numeros': _tipoJugada == 'parlet'
            ? _parletFijoController.text.trim()
            : _numerosSeleccionados.join(','),
        'tipo': _tipoJugada,
        'monto': double.parse(_montoController.text),
        'idmes': _mesSeleccionado ?? 0,
        'session': {
          'rolsession': 0,
          'usession': '',
          'psession': '',
        },
      };

      final resp = await _api.insertarJugada(jugadaData);
      if (resp.data is Map) {
        final data = resp.data['data'] ?? resp.data;
        if (data['error'] != null) {
          _showError(data['error'].toString());
        } else {
          // Intentar obtener el ticket
          final ticketResp = await _api.getTicket(jugadaData);
          if (ticketResp.data is Map) {
            final ticketData = ticketResp.data['data'] ?? ticketResp.data;
            _ticketGenerado = ticketData['numeroticket']?.toString() ??
                ticketData['ticket']?.toString();
          }
          _showTicketDialog();
        }
      }
    } catch (e) {
      _showError('Error al realizar la jugada: $e');
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _showError(String msg) {
    if (mounted) {
      setState(() => _error = msg);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    }
  }

  void _showTicketDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Jugada Realizada!',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (_ticketGenerado != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text('Ticket', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      _ticketGenerado!,
                      style: const TextStyle(
                        color: Color(0xFFE94560),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              '${_numerosSeleccionados.join(", ")} - ${_tipoJugada.toUpperCase()}',
              style: const TextStyle(color: Colors.white54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _numerosSeleccionados.clear();
                _ticketGenerado = null;
                _montoController.text = '1';
              });
            },
            child: const Text('Nueva Jugada', style: TextStyle(color: Color(0xFFE94560))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)));
    }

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
            'Hacer Jugada',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selector de tipo de jugada
              BetTypeSelector(
                tipos: _tiposJugada,
                selected: _tipoJugada,
                onSelect: (tipo) {
                  setState(() {
                    _tipoJugada = tipo;
                    _numerosSeleccionados.clear();
                    _montoDisponible = null;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Selector de mes
              if (_mesesDisponibles.isNotEmpty) ...[
                const Text('Mes', style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _mesesDisponibles.map((m) {
                    final selected = m.idMes == _mesSeleccionado;
                    return GestureDetector(
                      onTap: () => setState(() => _mesSeleccionado = m.idMes),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFE94560) : Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? const Color(0xFFE94560) : Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Text(
                          m.nombreMes ?? 'Mes ${m.idMes}',
                          style: TextStyle(
                            color: selected ? Colors.white : Colors.white54,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],

              // Input para Parlet (fijo)
              if (_tipoJugada == 'parlet') ...[
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: TextField(
                    controller: _parletFijoController,
                    style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 4),
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 2,
                    decoration: const InputDecoration(
                      hintText: 'Fijo (2 digitos)',
                      hintStyle: TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Grid de números (mini y grande)
              if (_tipoJugada != 'parlet')
                NumberSelector(
                  maxNumber: _maxNumber,
                  digitCount: _digitCount,
                  selectedNumbers: _numerosSeleccionados,
                  onNumberSelected: _onNumberSelected,
                ),

              const SizedBox(height: 24),

              // Monto disponible
              if (_montoDisponible != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Monto Disponible', style: TextStyle(color: Colors.white70)),
                      Text(
                        '\$${_montoDisponible!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              // Monto a apostar
              const Text('Monto a apostar', style: TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _montoButton('1'),
                  const SizedBox(width: 8),
                  _montoButton('5'),
                  const SizedBox(width: 8),
                  _montoButton('10'),
                  const SizedBox(width: 8),
                  _montoButton('20'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: TextField(
                        controller: _montoController,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          hintText: '\$',
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Números seleccionados resumen
              if (_numerosSeleccionados.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _numerosSeleccionados.map((n) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE94560).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          n,
                          style: const TextStyle(color: Color(0xFFE94560), fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              // Botones de acción
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _checkMontoDisponible,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Consultar', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _hacerJugada,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE94560),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text(
                                'Jugar',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _montoButton(String valor) {
    return GestureDetector(
      onTap: () => setState(() => _montoController.text = valor),
      child: Container(
        width: 50,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Center(
          child: Text('\$$valor', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}