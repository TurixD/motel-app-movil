// ARCHIVO GENERADO AUTOMATICAMENTE - NO EDITAR A MANO.
//
// Este archivo normalmente lo genera el CLI de FlutterFire con:
//   flutterfire configure
//
// Aqui se deja una PLANTILLA con la estructura esperada. Turi debe
// correr el comando anterior (con su cuenta de Firebase ya logueada)
// para que se reemplacen estos valores por los reales de su proyecto
// y poder tomar las capturas de la implementacion funcionando.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions no ha sido configurado para esta plataforma.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: 'REEMPLAZAR_CON_TU_APP_ID',
    messagingSenderId: 'REEMPLAZAR_CON_TU_SENDER_ID',
    projectId: 'motel-hacienda-del-sauz',
    storageBucket: 'motel-hacienda-del-sauz.appspot.com',
  );
}
