import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/core/providers/core_providers.dart';
import 'package:f_fitness/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:f_fitness/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:f_fitness/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:f_fitness/features/auth/domain/usecases/send_password_reset.dart';
import 'package:f_fitness/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:f_fitness/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:f_fitness/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:f_fitness/features/auth/domain/usecases/sign_out.dart';
import 'package:f_fitness/features/auth/domain/usecases/sign_up_with_email.dart';

final authLocalDatasourceProvider = Provider<AuthLocalDatasource>((ref) {
  return AuthLocalDatasource(ref.watch(localStorageProvider));
});

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasource(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final ready = ref.watch(firebaseReadyProvider);
  return AuthRepositoryImpl(
    remote: ready ? ref.watch(authRemoteDatasourceProvider) : null,
    local: ref.watch(authLocalDatasourceProvider),
    firebaseReady: ready,
  );
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthState();
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).asData?.value;
});

// Use cases
final signInWithEmailProvider = Provider<SignInWithEmail>(
  (ref) => SignInWithEmail(ref.watch(authRepositoryProvider)),
);

final signUpWithEmailProvider = Provider<SignUpWithEmail>(
  (ref) => SignUpWithEmail(ref.watch(authRepositoryProvider)),
);

final signInWithGoogleProvider = Provider<SignInWithGoogle>(
  (ref) => SignInWithGoogle(ref.watch(authRepositoryProvider)),
);

final signInWithAppleProvider = Provider<SignInWithApple>(
  (ref) => SignInWithApple(ref.watch(authRepositoryProvider)),
);

final sendPasswordResetProvider = Provider<SendPasswordReset>(
  (ref) => SendPasswordReset(ref.watch(authRepositoryProvider)),
);

final signOutProvider = Provider<SignOut>(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);
