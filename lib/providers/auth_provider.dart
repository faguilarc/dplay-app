import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _token;
  String? _errorMessage;
  PerfilUsuario? _perfil;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  String? get errorMessage => _errorMessage;
  PerfilUsuario? get perfil => _perfil;

  AuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      final nombreUsuario = prefs.getString('nombre_usuario');
      if (_token != null && nombreUsuario != null) {
        _isAuthenticated = true;
        await cargarPerfil();
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String nombreUsuario, String contrasenna) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Primero obtenemos el token Bearer con /login
      final loginResp = await _api.login(nombreUsuario, contrasenna);
      final loginData = loginResp.data;

      String? bearerToken;
      if (loginData is Map) {
        bearerToken = loginData['token'] ??
            loginData['access_token'] ??
            loginData['data']?['token'];
      }

      // Si no hay token en /login, intentar con /dplay/login
      if (bearerToken == null) {
        final dplayResp = await _api.dplayLogin(nombreUsuario, contrasenna);
        if (dplayResp.data == true || dplayResp.data == 'true') {
          // Credenciales correctas, pero necesitamos el token
          // Reintentar login para obtener token
          final retryResp = await _api.login(nombreUsuario, contrasenna);
          if (retryResp.data is Map) {
            bearerToken = retryResp.data['token'] ??
                retryResp.data['access_token'];
          }
        } else {
          _errorMessage = 'Credenciales incorrectas';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      if (bearerToken == null) {
        _errorMessage = 'No se pudo obtener el token de acceso';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _token = bearerToken;
      _isAuthenticated = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('nombre_usuario', nombreUsuario);

      await cargarPerfil();

      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        _errorMessage = 'Usuario o contrasena incorrectos';
      } else {
        _errorMessage = 'Error de conexion: ${e.message}';
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Error inesperado: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registrar({
    required String nombreUsuario,
    required String contrasenna,
    required String email,
    required String nombre,
    required String telefono,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final resp = await _api.registrarUsuario(
        nombreUsuario: nombreUsuario,
        contrasenna: contrasenna,
        email: email,
        nombre: nombre,
        telefono: telefono,
      );

      final data = resp.data;
      if (data is Map && (data['success'] == true || data['id'] != null)) {
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data?['message'] ?? data?['msg'] ?? 'Error al registrar';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on DioException catch (e) {
      _errorMessage = 'Error de conexion: ${e.message}';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Error inesperado: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> cargarPerfil() async {
    try {
      final resp = await _api.obtenerPerfil();
      if (resp.data != null) {
        _perfil = PerfilUsuario.fromJson(resp.data is Map
            ? resp.data as Map<String, dynamic>
            : {'data': resp.data});
        notifyListeners();
      }
    } catch (_) {
      // Perfil no disponible, no es critico
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('nombre_usuario');
    _token = null;
    _isAuthenticated = false;
    _perfil = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}