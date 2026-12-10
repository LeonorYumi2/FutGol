enum MatchFailure implements Exception {
  missingToken(
    'Configura el token de Football-Data.org para consultar partidos.',
  ),
  authentication('El token es inválido o no tiene acceso a estos partidos.'),
  rateLimited('Se alcanzó el límite de consultas. Inténtalo en un minuto.'),
  timeout('La consulta tardó demasiado. Inténtalo de nuevo.'),
  connection('No se pudo conectar. Comprueba tu conexión a internet.'),
  notFound('El partido solicitado no está disponible.'),
  server('Football-Data.org no pudo completar la consulta.'),
  invalidResponse('Football-Data.org devolvió una respuesta inesperada.');

  const MatchFailure(this.message);

  final String message;
}
