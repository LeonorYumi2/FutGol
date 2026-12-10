# FutGOL

Aplicación académica Flutter para consultar partidos de Football-Data.org API v4 en Android.

## Ejecución

Conecta un dispositivo Android o inicia un emulador. Proporciona tu token
mediante una variable de entorno en tu sesión de PowerShell y ejecuta:

```powershell
flutter pub get
flutter run --dart-define=FOOTBALL_API_KEY="$env:FOOTBALL_API_KEY"
```

Usa una clave de desarrollo. El valor de `--dart-define` se incorpora a la
aplicación compilada, así que evita distribuir compilaciones con tu clave.

## Verificación

```powershell
dart format lib test
flutter analyze
flutter test
```

Las pruebas emplean un repositorio simulado y respuestas interceptadas de Dio.
Pueden ejecutarse sin token ni acceso a Football-Data.org.

## API

- La cobertura y la disponibilidad de resultados dependen del plan.
- El plan gratuito permite 10 peticiones por minuto.
- Los datos opcionales como el marcador, el estadio y los escudos pueden faltar.
- Si el día local abarca dos fechas UTC, FutGOL incluye ambas en una sola consulta
  y conserva los partidos comprendidos entre las dos medianoches locales.

[Políticas de la API](https://docs.football-data.org/general/v4/policies.html) ·
[Planes](https://www.football-data.org/pricing) ·
[Recurso de partido](https://docs.football-data.org/general/v4/match.html)
