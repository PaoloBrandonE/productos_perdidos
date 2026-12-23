# Campus Encuentra para Android

Aplicación Flutter nativa, no un WebView. Paquete com.campusencuentra.app, nombre visible Campus Encuentra. Requiere Android 7.0/API 24 o posterior.

Firebase Android está registrado en objetos-perdidos-a8668. El archivo google-services.json y config/dev.local.json se mantienen localmente, excluidos de Git; google-services.example.json es una plantilla sin clave real. Los valores cliente de Firebase son públicos por diseño; cuentas, publicaciones, moderación y base64 usan la misma base que la web. No se habilitó Cloud Storage ni se cambió la facturación.

## Desarrollo

```powershell
flutter pub get
flutter devices
flutter run -d ID_DEL_DISPOSITIVO --dart-define-from-file=config/dev.local.json
```

Requiere Android SDK, JDK compatible y las licencias necesarias del SDK. Revisar flutter doctor -v. Para un dispositivo físico habilitar depuración USB y autorizar el equipo en el teléfono.

El selector de fotografías permite cámara o galería. Usa los selectores/intents de Android; no solicita acceso general al almacenamiento. La imagen sigue convirtiéndose a JPEG/base64 con los mismos límites del MVP. Si Android cierra la actividad durante la selección, la app recupera la fotografía al arrancar y ofrece «Usar fotografía recuperada» en el formulario. Al cerrar sesión se descarta esa recuperación. No se recupera automáticamente el texto de un formulario que Android haya cerrado.

## APK firmada

```powershell
flutter build apk --release --dart-define-from-file=config/dev.local.json
```

Resultado: build/app/outputs/flutter-apk/app-release.apk. La firma de esta instalación se mantiene local en android/app/campus-encuentra-upload.jks y android/key.properties, excluidos de Git. Conservar ambos archivos en una copia privada: son necesarios para publicar actualizaciones instalables sobre la misma aplicación.

En otra máquina, configurar un almacén propio y android/key.properties antes de compilar release:

```properties
storePassword=CONTRASENA_LOCAL
keyPassword=CONTRASENA_LOCAL
keyAlias=campus-encuentra
storeFile=campus-encuentra-upload.jks
```

No subir contraseñas ni keystores al repositorio. Esta entrega es para instalación directa del APK; no se publicó en Google Play.

Para reducir presión en C:, se puede usar una caché Gradle y temporales en E: dentro de work (ignorado por Git):

```powershell
New-Item -ItemType Directory -Path work/tmp,work/gradle-home -Force
$env:TEMP=(Resolve-Path work/tmp).Path
$env:TMP=$env:TEMP
$env:GRADLE_USER_HOME=(Resolve-Path work/gradle-home).Path
flutter build apk --release --dart-define-from-file=config/dev.local.json
```

Firebase Emulator Suite en el emulador Android debe usar FIREBASE_EMULATOR_HOST=10.0.2.2, no localhost. El APK normal usa Firebase real.

Kotlin 2.4.21 se usa para la compatibilidad con Firebase Android. La compilación incremental se deshabilita para evitar conflictos entre el caché Pub en C: y el proyecto en E:.

## Descargar la APK

La entrega instalable está en GitHub Releases:

https://github.com/PaoloBrandonE/productos_perdidos/releases/download/android-v1.0.0/CampusEncuentra-Android.apk

Firebase Hosting Spark no admite archivos APK; no se cambió la facturación. Para instalar, descargar el archivo en el teléfono y abrirlo. Esta entrega se comprobó en un emulador Android; no se publicó en Google Play.
