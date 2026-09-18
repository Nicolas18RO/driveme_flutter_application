abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, [this.code]);

  @override
  String toString() => '$runtimeType: $message${code != null ? ' (code: $code)' : ''}';
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error en el servidor de Firebase', super.code]);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Error de autenticación', super.code]);
}

class LocationFailure extends Failure {
  const LocationFailure([super.message = 'Error al obtener la ubicación GPS', super.code]);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permisos de ubicación denegados', super.code]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión a internet', super.code]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recurso no encontrado', super.code]);
}
