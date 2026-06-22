# Motel App Movil

App movil para la gestion interna del Motel Hacienda del Sauz.
Proyecto Integrador - Soluciones de Programacion Movil (UVM).

## Funcionalidad

- Login por rol (recepcion, limpieza, mantenimiento) con Firebase Auth.
- CRUD de habitaciones (estado: disponible / ocupada / limpieza).
- CRUD de reportes de mantenimiento generados desde el detalle de cada habitacion.
- Persistencia en tiempo real con Firebase Firestore.

## Como correrla

1. Instala Flutter (https://docs.flutter.dev/get-started/install).
2. Instala las dependencias:
   ```
   flutter pub get
   ```
3. Crea un proyecto en https://console.firebase.google.com y activa
   Authentication (correo/contrasena) y Firestore.
4. Genera tu `lib/firebase_options.dart` real con:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
5. Corre la app en un emulador o dispositivo conectado:
   ```
   flutter run
   ```

## Pruebas de seguridad

- **Estaticas**: `python3 security/static_analysis.py` (no requiere Flutter, solo Python 3).
- **Dinamicas**: `python3 security/dynamic_test_mobsf.py ruta/a/tu/app.apk` usando MobSF
  (instrucciones de instalacion con Docker dentro del propio script).

## Estructura

```
lib/
  models/        -> Habitacion, ReporteMantenimiento
  services/       -> FirebaseService (CRUD), AuthService (login)
  screens/         -> Login, Home, Habitaciones, Detalle, Reportes, Perfil
security/
  static_analysis.py        -> analisis estatico
  dynamic_test_mobsf.py      -> automatizacion de analisis dinamico con MobSF
```
