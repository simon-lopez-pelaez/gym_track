import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dtos/usuario_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  // Mientras se registra, la sesión se reporta como cerrada para que la app
  // no entre al menú por un instante.
  bool _registrando = false;

  @override
  Stream<Usuario?> observarSesion() {
    late final StreamController<Usuario?> control;
    StreamSubscription<User?>? subSesion;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? subDatos;

    control = StreamController<Usuario?>(
      onListen: () {
        subSesion = _auth.authStateChanges().listen(
          (user) {
            // Si cambia la sesión, se deja de escuchar al usuario anterior.
            subDatos?.cancel();
            subDatos = null;
            if (user == null || _registrando) {
              control.add(null);
              return;
            }
            subDatos = _db
                .collection('usuarios')
                .doc(user.uid)
                .snapshots()
                .listen(
              (doc) {
                if (!doc.exists) {
                  control.add(
                    Usuario(
                      id: user.uid,
                      nombre: user.displayName ?? '',
                      correo: user.email ?? '',
                    ),
                  );
                  return;
                }
                control.add(UsuarioDto.fromDoc(doc).aEntidad());
              },
              onError: (Object e) {
                control.addError(
                  e is FirebaseException ? Falla(e.code) : const Falla('error'),
                );
              },
            );
          },
          onError: (Object e) {
            control.addError(
              e is FirebaseException ? Falla(e.code) : const Falla('error'),
            );
          },
        );
      },
      onCancel: () {
        subDatos?.cancel();
        subSesion?.cancel();
      },
    );
    return control.stream;
  }

  @override
  Future<void> iniciarSesion(String correo, String clave) async {
    try {
      await _auth.signInWithEmailAndPassword(email: correo, password: clave);
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  @override
  Future<void> registrar(String nombre, String correo, String clave) async {
    _registrando = true;
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: correo,
        password: clave,
      );
      try {
        await _db.collection('usuarios').doc(credencial.user!.uid).set({
          'nombre': nombre,
          'correo': correo,
          'rol': 'usuario',
          'premium': false,
        });
      } catch (_) {
        // Si no se pudo guardar el perfil, se quita la cuenta recién creada.
        await credencial.user!.delete();
        rethrow;
      }
      await _auth.signOut();
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    } finally {
      _registrando = false;
    }
  }

  @override
  Future<void> cerrarSesion() => _auth.signOut();
}