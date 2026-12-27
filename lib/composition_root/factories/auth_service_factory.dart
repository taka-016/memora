import 'package:memora/composition_root/providers/app_availability_providers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/services/auth_service.dart';
import 'package:memora/infrastructure/services/firebase_auth_service.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthServiceFactory.create(ref: ref);
});

class AuthServiceFactory {
  static AuthService create({required Ref ref}) => FirebaseAuthService(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    ensureAvailable: ref.watch(ensureAppAvailableForMutationProvider),
  );
}
