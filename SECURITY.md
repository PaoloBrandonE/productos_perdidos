# Configuración Firebase y alertas de claves cliente

Los identificadores y API keys cliente de Firebase son públicos por diseño; no conceden privilegios administrativos. No deben confundirse con credenciales de servicio, tokens privados, contraseñas o claves de firma. Referencia: https://firebase.google.com/docs/projects/api-keys

Para evitar valores literales y nuevas alertas en el repositorio:

- Dart lee las API keys mediante dart-define, sin valores predeterminados.
- config/dev.example.json y android/app/google-services.example.json no contienen claves reales.
- config/dev.local.json y android/app/google-services.json son locales y se ignoran en Git.
- scripts/configure_firebase.ps1 obtiene los archivos locales con una sesión Firebase autorizada, sin imprimir sus valores.
- Todas las compilaciones de entrega usan --dart-define-from-file=config/dev.local.json.
- La prueba source_config_hygiene_test.dart impide reintroducir claves literales en las plantillas.

Las API keys siguen incluyéndose en los clientes compilados, como exige Firebase. Moverlas a dart-define no las convierte en secretos ni sustituye autenticación, reglas o App Check.

## Restricciones aplicadas

- Clave web: únicamente los dominios objetos-perdidos-a8668.web.app y objetos-perdidos-a8668.firebaseapp.com y desarrollo local en puertos 8099/8100.
- Clave Android: paquete com.campusencuentra.app y certificados de firma autorizados de esta instalación.
- Allowlist de las claves: servicios Firebase de autenticación, tokens, Firestore y servicios Firebase auxiliares. Se retiraron servicios no utilizados, como SQL Admin y Firebase AI.
- Los perfiles y documentos privados continúan protegidos por firestore.rules; la API key no sustituye esas reglas.
- La API key Android de la APK ya entregada se mantiene para no invalidar instalaciones. No se revocaron identificadores cliente ni se reescribió el historial Git.

Al usar otro certificado de depuración o de publicación, registrar su huella pública en las restricciones Android antes de probar contra producción; los emuladores Firebase son la alternativa para pruebas aisladas.

Las detecciones históricas de estas dos claves se documentan como configuración pública Firebase después de revisar restricciones y verificar acceso. No se deshabilita el escaneo de GitHub. Si aparece una credencial privada real, revocarla y tratarla como incidente; no aplicar a esa credencial la clasificación de una clave cliente Firebase.