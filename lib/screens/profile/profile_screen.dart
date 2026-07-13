import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _api = ApiService();
  bool _isLoadingStats = true;
  double _totalApostado = 0;
  int _totalTickets = 0;
  String _versionApp = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final now = DateTime.now();
      final resp = await _api.finalSales({
        'fechainicio': '${now.year}-${now.month.toString().padLeft(2, '0')}-01',
        'fechafin':
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
        'start': 0,
        'limit': 1,
      });
      if (resp.data is Map) {
        final data = resp.data['data'] ?? resp.data;
        if (data is Map) {
          _totalTickets = data['total'] ?? data['count'] ?? 0;
          _totalApostado = (data['totalMonto'] ?? data['sum'] ?? 0).toDouble();
        }
      }

      final verResp = await _api.getVersionApp();
      if (verResp.data is Map) {
        _versionApp = verResp.data['version'] ??
            verResp.data['data']?['version']?.toString() ??
            '1.0.0';
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoadingStats = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final perfil = auth.perfil;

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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Avatar
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE94560), Color(0xFF0F3460)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                perfil?.nombre ?? 'Jugador',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '@${perfil?.nombreUsuario ?? "usuario"}',
                style: TextStyle(color: Colors.white.withOpacity(0.5)),
              ),
              const SizedBox(height: 28),

              // Estadísticas
              if (!_isLoadingStats)
                Row(
                  children: [
                    _statCard('Tickets', _totalTickets.toString(), Icons.confirmation_number),
                    const SizedBox(width: 12),
                    _statCard('Apostado', '\$${_totalApostado.toStringAsFixed(0)}', Icons.attach_money),
                  ],
                ),
              const SizedBox(height: 24),

              // Opciones del perfil
              _menuOption(
                icon: Icons.person_outline,
                title: 'Editar Perfil',
                subtitle: 'Nombre, email, telefono',
                onTap: () => _showEditProfileDialog(auth),
              ),
              _menuOption(
                icon: Icons.notifications_outlined,
                title: 'Notificaciones',
                subtitle: 'Configurar alertas',
                onTap: () {},
              ),
              _menuOption(
                icon: Icons.info_outline,
                title: 'Version de la App',
                subtitle: 'v$_versionApp',
                onTap: () {},
              ),
              _menuOption(
                icon: Icons.privacy_tip_outlined,
                title: 'Terminos y Condiciones',
                subtitle: 'Juega de forma responsable',
                onTap: () {},
              ),

              const SizedBox(height: 32),

              // Botón cerrar sesión
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    auth.logout();
                    context.go('/login');
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Cerrar Sesion',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFE94560), size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.white.withOpacity(0.06)),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white54, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.2)),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(AuthProvider auth) {
    final nombreCtrl = TextEditingController(text: auth.perfil?.nombre ?? '');
    final emailCtrl = TextEditingController(text: auth.perfil?.email ?? '');
    final telefonoCtrl = TextEditingController(text: auth.perfil?.telefono ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Editar Perfil', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildEditField(nombreCtrl, 'Nombre', Icons.person_outline),
            const SizedBox(height: 12),
            _buildEditField(emailCtrl, 'Email', Icons.email_outlined),
            const SizedBox(height: 12),
            _buildEditField(telefonoCtrl, 'Telefono', Icons.phone_outlined),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _api.actualizarPerfil({
                  'nombre': nombreCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'telefono': telefonoCtrl.text.trim(),
                });
                await auth.cargarPerfil();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Perfil actualizado'), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE94560),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField(TextEditingController ctrl, String hint, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white38),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}