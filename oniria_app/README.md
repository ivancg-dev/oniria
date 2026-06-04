# Oniria

Oniria es una aplicacion Flutter para escribir, organizar y volver a leer
entradas personales. El front consume la API Spring Boot de `../oniria-api`.

## Requisitos

- Flutter compatible con Dart `3.12` o posterior.
- Un backend Oniria accesible desde el dispositivo o navegador.
- HTTPS para cualquier compilacion de release.

## Desarrollo

Instala dependencias:

```powershell
flutter pub get
```

Ejecuta Android Emulator contra la API local:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8089/api
```

Ejecuta web contra la API local:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8089/api
```

Para web, el backend debe permitir el origen del front mediante
`CORS_ALLOWED_ORIGINS`, por ejemplo:

```powershell
$env:CORS_ALLOWED_ORIGINS='http://localhost:*,http://127.0.0.1:*'
```

## Release

La aplicacion valida que `API_BASE_URL` use HTTPS en release:

```powershell
flutter build web --dart-define=API_BASE_URL=https://api.example.com/api
flutter build appbundle --dart-define=API_BASE_URL=https://api.example.com/api
```

Android ya no firma releases con la clave de debug. Crea una clave de subida,
copia `android/key.properties.example` como `android/key.properties` y sustituye
sus valores. `key.properties` y los archivos de claves estan ignorados por Git.
El build de release falla de forma intencionada si falta esta configuracion.

Para compilar Windows, instala tambien el componente opcional `C++ ATL` de
Visual Studio Build Tools. `flutter doctor` puede mostrar Visual Studio como
correcto aunque ese componente concreto no este instalado.

## Verificacion

```powershell
flutter analyze
flutter test
```
