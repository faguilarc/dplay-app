import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import '../../widgets/jugada_card.dart';
import '../../widgets/quick_action_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  List<JugadaDiaria> _jugadas = [];
  bool _isLoadingResultados = true;
  int _unreadNotifications = 0;
  bool _appHabilitada = true;
  String? _anioActivo;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Cargar año activo
      final annoResp = await _api.getAnnoActivo();
      if (annoResp.data is Map) {
        _anioActivo = annoResp.data['data']?['anno']?.toString() ??
            annoResp.data['anno']?.toString();
      }

      // Cargar si la app está habilitada
      final infoResp = await _api.getInfoHabilitarApp();
      if (infoResp.data is Map) {
        _appHabilitada = infoResp.data['habilitada'] != false &&
            infoResp.data['data']?['habilitada'] != false;
      }

      // Cargar jugadas diarias
      final jugadasResp = await _api.getJugadaDiaria({
        'anno': _anioActivo ?? DateTime.now().year.toString(),
      });
      if (jugadasResp.data is Map) {
        final data = jugadasResp.data['data'] ?? jugadasResp.data;
        if (data is List) {
          _jugadas =
              data.map((e) => JugadaDiaria.fromJson(e)).toList();
        } else if (data is Map) {
          // Podría ser un solo resultado
          _jugadas = [JugadaDiaria.fromJson(Map<String, dynamic>.from(data))];
        }
      }

      // Cargar notificaciones no leídas
      final notifResp = await _api.listarNotificaciones({
        'idusuario': context.read<AuthProvider>().perfil?.id ?? 0,
        'leida': 0,
        'start': 0,
        'limit': 50,
      });
      if (notifResp.data is Map) {
        final notifData = notifResp.data['data'] ?? notifResp.data;
        if (notifData is List) {
          _unreadNotifications = notifData.length;
        }
      }
    } catch (e) {
      debugPrint('Error cargando datos home: $e');
    }

    if (mounted) {
      setState(() {
        _isLoadingResultados = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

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
          title: Row(
            children: [
              const Text(
                'DPlay',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'EN LINEA',
                  style: TextStyle(color: Colors.green, fontSize: 10),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Badge(
                isLabelVisible: _unreadNotifications > 0,
                label: Text(_unreadNotifications.toString()),
                child: const Icon(Icons.notifications_none, color: Colors.white),
              ),
              onPressed: () => context.push('/notifications'),
            ),
          ],
        ),
        body: RefreshIndicator(
          color: const Color(0xFFE94560),
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Saludo
                Text(
                  'Hola, ${auth.perfil?.nombreUsuario ?? "Jugador"}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _appHabilitada
                      ? 'Juega y gana con DPlay'
                      : 'La app esta deshabilitada temporalmente',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),

                // Acciones rápidas
                Row(
                  children: [
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.casino_rounded,
                        label: 'Jugar',
                        color: const Color(0xFFE94560),
                        onTap: () => context.go('/bet'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.emoji_events_rounded,
                        label: 'Resultados',
                        color: const Color(0xFF533483),
                        onTap: () => context.go('/results'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.confirmation_number_rounded,
                        label: 'Tickets',
                        color: const Color(0xFF0F3460),
                        onTap: () => context.go('/tickets'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Últimos resultados
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Resultados del Dia',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Ver todos',
                      style: TextStyle(
                        color: Color(0xFFE94560),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_isLoadingResultados)
                  _buildShimmerResultados()
                else if (_jugadas.isEmpty)
                  _buildEmptyResultados()
                else
                  ..._jugadas.map((j) => JugadaCard(jugada: j)).toList(),

                const SizedBox(height: 28),

                // Banner promocional
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE94560), Color(0xFF0F3460)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gana mas con DPlay',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Realiza tus jugadas y gana grandes premios. Juega responsablemente.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => context.go('/bet'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFFE94560),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Jugar Ahora',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerResultados() {
    return Column(
      children: List.generate(
        3,
        (i) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyResultados() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.hourglass_empty, color: Colors.white.withOpacity(0.3), size: 40),
          const SizedBox(height: 8),
          Text(
            'Aun no hay resultados del dia',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
          ),
        ],
      ),
    );
  }
}