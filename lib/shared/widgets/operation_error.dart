import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

/// Spanish user feedback without exposing SDK stack traces or private details.
String operationError(Object error) {
  if (error is StateError) return error.message.toString();
  if (error is FormatException) return error.message;
  if (error is PlatformException) {
    if (error.code == 'camera_access_denied' ||
        error.code == 'photo_access_denied') {
      return 'Permite el acceso a la cámara o las fotos en los ajustes del teléfono.';
    }
    return 'No se pudo abrir la cámara o la galería. Intenta nuevamente.';
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Correo o contraseña incorrectos.',
      'email-already-in-use' =>
        'Este correo ya está registrado. Inicia sesión.',
      'invalid-email' => 'Escribe un correo válido.',
      'weak-password' => 'Usa una contraseña de al menos 8 caracteres.',
      'permission-denied' => 'No tienes permiso para realizar esta operación.',
      'unavailable' || 'network-request-failed' =>
        'No hay conexión. Revisa tu red y vuelve a intentar.',
      'too-many-requests' => 'Demasiados intentos. Espera y vuelve a intentar.',
      'failed-precondition' =>
        'La base de datos está preparando un índice. Intenta nuevamente más tarde.',
      _ => 'No se pudo completar la operación. Intenta nuevamente.',
    };
  }
  return 'No se pudo completar la operación. Intenta nuevamente.';
}
