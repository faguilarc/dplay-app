import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Agregar token Bearer si existe
        final token = await _getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        debugPrint('REQUEST: ${options.method} ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint('RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        debugPrint('ERROR: ${error.response?.statusCode} ${error.requestOptions.path}');
        debugPrint('ERROR BODY: ${error.response?.data}');
        return handler.next(error);
      },
    ));
  }

  Future<String?> _getToken() async {
    // Se obtiene del AuthProvider via SharedPreferences
    // Para no crear dependencia circular, leemos directo de SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance(); // ignore: deprecated_member_use
      return prefs.getString('auth_token');
    } catch (_) {
      return null;
    }
  }

  // IMPORTANTE: Agregar este import al inicio del archivo:
  // import 'package:shared_preferences/shared_preferences.dart';

  // === LOGIN ===
  Future<Response> login(String username, String password) {
    return _dio.post(ApiConfig.login, data: {
      'username': username,
      'password': password,
    });
  }

  Future<Response> dplayLogin(String nombreUsuario, String contrasenna) {
    return _dio.get(ApiConfig.dplayLogin, queryParameters: {
      'nombreusuario': nombreUsuario,
      'contrasenna': contrasenna,
    });
  }

  // === REGISTRO ===
  Future<Response> registrarUsuario({
    required String nombreUsuario,
    required String contrasenna,
    required String email,
    required String nombre,
    required String telefono,
  }) {
    return _dio.post(ApiConfig.registrarUsuario, data: {
      'nombreusuario': nombreUsuario,
      'contrasenna': contrasenna,
      'email': email,
      'nombre': nombre,
      'telefono': telefono,
    });
  }

  Future<Response> verificarCredencialesActivo(String nombreUsuario, String contrasenna) {
    return _dio.post(ApiConfig.verificarCredencialesActivo, data: {
      'nombreusuario': nombreUsuario,
      'contrasenna': contrasenna,
    });
  }

  // === PERFIL ===
  Future<Response> obtenerPerfil() {
    return _dio.get(ApiConfig.obtenerPerfilUsuario);
  }

  Future<Response> crearPerfil(Map<String, dynamic> datos) {
    return _dio.post(ApiConfig.crearPerfilUsuario, data: datos);
  }

  Future<Response> actualizarPerfil(Map<String, dynamic> datos) {
    return _dio.post(ApiConfig.actualizarPerfilUsuario, data: datos);
  }

  Future<Response> getDatosUsuario() {
    return _dio.get(ApiConfig.getDatosUsuario);
  }

  // === JUGADAS ===
  Future<Response> insertarJugada(Map<String, dynamic> jugada) {
    return _dio.post(ApiConfig.insertarJugada, data: jugada);
  }

  Future<Response> getMontoDisponible(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.getMontoDisponible, data: params);
  }

  Future<Response> getTicket(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.getTicket, data: params);
  }

  Future<Response> finalSales(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.finalSales, data: params);
  }

  Future<Response> getDatosPersonalesTicket(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.getDatosPersonalesTicket, data: params);
  }

  Future<Response> deleteTicket(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.deleteTicket, data: params);
  }

  // === RESULTADOS ===
  Future<Response> getJugadaDiaria(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.getJugadaDiaria, data: params);
  }

  Future<Response> buscarJugadaPremiada(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.buscarJugadaPremiada, data: params);
  }

  // === PARLET ===
  Future<Response> getParletDisponible(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.getParletDisponible, data: params);
  }

  // === NOTIFICACIONES ===
  Future<Response> listarNotificaciones(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.listarNotificacion, data: params);
  }

  Future<Response> notificacionLeida(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.notificacionLeida, data: params);
  }

  // === MESES / AÑOS ===
  Future<Response> getAnnos() {
    return _dio.get(ApiConfig.getAnnos);
  }

  Future<Response> getAnnoActivo() {
    return _dio.get(ApiConfig.getAnnoActivo);
  }

  Future<Response> getNomMeses() {
    return _dio.get(ApiConfig.getNomMeses);
  }

  // === INFO APP ===
  Future<Response> getVersionApp() {
    return _dio.get(ApiConfig.getVersionApp);
  }

  Future<Response> getInfoHabilitarApp() {
    return _dio.get(ApiConfig.getInfoHabilitarApp);
  }

  // === RANGOS ===
  Future<Response> getRango() {
    return _dio.post(ApiConfig.getRango, data: {});
  }

  Future<Response> getMesProductoListeroJugada(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.getMesProductoListeroJugada, data: params);
  }

  // === PAGO ===
  Future<Response> crearPagoEz(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.crearPagoEz, data: params);
  }

  Future<Response> confirmarPagoEz(Map<String, dynamic> params) {
    return _dio.post(ApiConfig.confirmarPagoEz, data: params);
  }

  Dio get dio => _dio;
}