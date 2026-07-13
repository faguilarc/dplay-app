class AuthResponse {
  final bool success;
  final String? token;
  final String? message;
  final dynamic data;

  AuthResponse({
    required this.success,
    this.token,
    this.message,
    this.data,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] ?? json['status'] == 200,
      token: json['token'] ?? json['access_token'] ?? json['data']?['token'],
      message: json['message'] ?? json['msg'] ?? json['error'],
      data: json['data'],
    );
  }
}

class JugadaDiaria {
  final int? id;
  final String? jugadaDia;
  final String? jugadaNoche;
  final String? fecha;
  final String? mes;
  final int? anno;

  JugadaDiaria({
    this.id,
    this.jugadaDia,
    this.jugadaNoche,
    this.fecha,
    this.mes,
    this.anno,
  });

  factory JugadaDiaria.fromJson(Map<String, dynamic> json) {
    return JugadaDiaria(
      id: json['id'],
      jugadaDia: json['jugadadia'] ?? json['jugada_dia'] ?? json['jugadaDia'],
      jugadaNoche: json['jugadanoche'] ?? json['jugada_noche'] ?? json['jugadaNoche'],
      fecha: json['fecha'],
      mes: json['mes'],
      anno: json['anno'] ?? json['year'],
    );
  }
}

class Ticket {
  final int? id;
  final String? numeroTicket;
  final String? numeros;
  final double? monto;
  final String? fecha;
  final String? estado;
  final String? tipo; // mini, grande, parlet
  final String? jugadaDia;
  final String? jugadaNoche;
  final String? nombreContacto;
  final String? telefonoContacto;

  Ticket({
    this.id,
    this.numeroTicket,
    this.numeros,
    this.monto,
    this.fecha,
    this.estado,
    this.tipo,
    this.jugadaDia,
    this.jugadaNoche,
    this.nombreContacto,
    this.telefonoContacto,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      numeroTicket: json['numeroticket'] ?? json['numeroTicket'],
      numeros: json['numeros'],
      monto: (json['monto'] ?? 0).toDouble(),
      fecha: json['fecha'],
      estado: json['estado'] ?? json['status'],
      tipo: json['tipo'] ?? json['type'],
      jugadaDia: json['jugadadia'] ?? json['jugadaDia'],
      jugadaNoche: json['jugadanoche'] ?? json['jugadaNoche'],
      nombreContacto: json['nombrecontacto'] ?? json['nombreContacto'],
      telefonoContacto: json['telefonocontacto'] ?? json['telefonoContacto'],
    );
  }
}

class Parlet {
  final String? fijo;
  final String? parlet;
  final double? monto;

  Parlet({this.fijo, this.parlet, this.monto});

  factory Parlet.fromJson(Map<String, dynamic> json) {
    return Parlet(
      fijo: json['fijo']?.toString(),
      parlet: json['parlet']?.toString(),
      monto: (json['monto'] ?? 0).toDouble(),
    );
  }
}

class Notificacion {
  final int? id;
  final String? titulo;
  final String? mensaje;
  final String? fecha;
  final int? leida;

  Notificacion({
    this.id,
    this.titulo,
    this.mensaje,
    this.fecha,
    this.leida,
  });

  factory Notificacion.fromJson(Map<String, dynamic> json) {
    return Notificacion(
      id: json['id'],
      titulo: json['titulo'] ?? json['title'],
      mensaje: json['mensaje'] ?? json['message'],
      fecha: json['fecha'],
      leida: json['leida'] ?? 0,
    );
  }
}

class PerfilUsuario {
  final int? id;
  final String? nombre;
  final String? email;
  final String? telefono;
  final String? nombreUsuario;
  final String? foto;

  PerfilUsuario({
    this.id,
    this.nombre,
    this.email,
    this.telefono,
    this.nombreUsuario,
    this.foto,
  });

  factory PerfilUsuario.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;
    return PerfilUsuario(
      id: data['id'],
      nombre: data['nombre'] ?? data['name'],
      email: data['email'],
      telefono: data['telefono'],
      nombreUsuario: data['nombreusuario'] ?? data['username'],
      foto: data['foto'] ?? data['avatar'],
    );
  }
}

class MesProducto {
  final int? idMes;
  final String? nombreMes;
  final int? activo;
  final List<ProductoJugada>? productos;

  MesProducto({this.idMes, this.nombreMes, this.activo, this.productos});

  factory MesProducto.fromJson(Map<String, dynamic> json) {
    return MesProducto(
      idMes: json['idmes'] ?? json['idMes'],
      nombreMes: json['nombremes'] ?? json['nombreMes'],
      activo: json['activo'],
      productos: (json['productos'] as List<dynamic>?)
              ?.map((e) => ProductoJugada.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ProductoJugada {
  final int? id;
  final String? nombre;
  final int? activo;

  ProductoJugada({this.id, this.nombre, this.activo});

  factory ProductoJugada.fromJson(Map<String, dynamic> json) {
    return ProductoJugada(
      id: json['id'],
      nombre: json['nombre'] ?? json['name'],
      activo: json['activo'],
    );
  }
}

class Rango {
  final int? mini;
  final int? grande;

  Rango({this.mini, this.grande});

  factory Rango.fromJson(Map<String, dynamic> json) {
    return Rango(
      mini: json['mini'] ?? json['rangoMini'],
      grande: json['grande'] ?? json['rangoGrande'],
    );
  }
}