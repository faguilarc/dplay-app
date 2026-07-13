class ApiConfig {
  // Base URL de la API - cambiar según el servidor
  static const String baseUrl = 'https://srv53118-206152.vps.etecsa.cu/api';

  // Endpoints - Auth
  static const String login = '/login';
  static const String dplayLogin = '/dplay/login';

  // Endpoints - Usuarios UX (jugadores)
  static const String registrarUsuario = '/ux/registrarUsuario';
  static const String activarUsuario = '/ux/activarUsuario';
  static const String eliminarCuenta = '/ux/eliminarCuenta';
  static const String obtenerPerfilUsuario = '/ux/obtenerPerfilUsuario';
  static const String crearPerfilUsuario = '/ux/crearPerfilUsuario';
  static const String actualizarPerfilUsuario = '/ux/actualizarPerfilUsuario';
  static const String getDatosUsuario = '/ux/getDatosUsuario';
  static const String esUsuarioActivo = '/ux/esUsuarioActivo';
  static const String verificarCredencialesActivo = '/ux/verificarCredencialesActivo';
  static const String getNuevoCodigoActivacion = '/ux/getNuevoCodigoActivacion';

  // Endpoints - Jugadas DPlay
  static const String insertarJugada = '/dplay/insertarJugada';
  static const String getMontoDisponible = '/dplay/getMontoDisponible';
  static const String getTicket = '/dplay/getTicket';
  static const String finalSales = '/dplay/finalSales';
  static const String getDatosPersonalesTicket = '/dplay/getDatosPersonalesTicket';
  static const String deleteTicket = '/dplay/deleteTicket';
  static const String encriptarNumTicket = '/dplay/encriptarNumTicket';

  // Endpoints - Resultados
  static const String getJugadaDiaria = '/dplay/getJugadaDiaria';
  static const String insertarJugadaDiaria = '/dplay/insertarJugadaDiaria';
  static const String buscarJugadaPremiada = '/dplay/buscarJugadaPremiada';
  static const String buscarJugada = '/dplay/buscarJugada';

  // Endpoints - Parlet
  static const String getParletDisponible = '/dplay/getParletDisponible';
  static const String excluirParlet = '/dplay/exculirParlet';

  // Endpoints - Notificaciones
  static const String listarNotificacion = '/dplay/listarNotificacion';
  static const String notificacionLeida = '/dplay/notificacionLeida';
  static const String eliminarNotificacion = '/dplay/eliminarNotificacion';
  static const String insertarNotificacion = '/dplay/insertarNotificacion';

  // Endpoints - Meses / Años
  static const String getAnnos = '/dplay/getAnnos';
  static const String getAnnoActivo = '/dplay/getAnnoActivo';
  static const String getNomMeses = '/dplay/getNomMeses';

  // Endpoints - Info App
  static const String getVersionApp = '/ux/getVersionApp';
  static const String getInfoHabilitarApp = '/dplay/getInfoHabilitarApp';

  // Endpoints - Mini y Grande (rangos)
  static const String getRango = '/dplay/getRango';
  static const String getMesProductoListeroJugada = '/dplay/getMesProductoListeroJugada';
  static const String getDineroRecaudadoListero = '/dplay/getDineroRecaudadoListero';

  // Pago Enzona
  static const String pagoEZ = '/ux/pagoEZ';
  static const String crearPagoEz = '/ux/crearPagoEz';
  static const String confirmarPagoEz = '/ux/confirmarPagoEz';
  static const String getTokenEz = '/ux/getTokenEz';

  // Nomencladores
  static const String getNomRoles = '/dplay/getNomRoles';
}