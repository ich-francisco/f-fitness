import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/profile/domain/usecases/change_password.dart';
import 'package:f_fitness/features/profile/domain/usecases/update_profile.dart';

final updateProfileUseCaseProvider = Provider<UpdateProfile>(
  (ref) => UpdateProfile(ref.watch(authRepositoryProvider)),
);

final changePasswordUseCaseProvider = Provider<ChangePassword>(
  (ref) => ChangePassword(ref.watch(authRepositoryProvider)),
);

class ProfileActionState {
  const ProfileActionState({
    this.isLoading = false,
    this.errorMessage,
  });

  final bool isLoading;
  final String? errorMessage;
}

class ProfileController extends Notifier<ProfileActionState> {
  @override
  ProfileActionState build() => const ProfileActionState();

  Future<bool> updateName(String name) async {
    if (state.isLoading) return false;
    state = const ProfileActionState(isLoading: true);
    final result = await ref.read(updateProfileUseCaseProvider)(name);
    return result.when(
      success: (_) {
        ref.invalidate(authStateProvider);
        state = const ProfileActionState();
        return true;
      },
      error: (failure) {
        state = ProfileActionState(errorMessage: failure.message);
        return false;
      },
    );
  }

  Future<bool> updatePhoto(String? photoUrl) async {
    if (state.isLoading) return false;
    state = const ProfileActionState(isLoading: true);
    final result =
        await ref.read(authRepositoryProvider).updateProfilePhoto(photoUrl);
    return result.when(
      success: (_) {
        ref.invalidate(authStateProvider);
        state = const ProfileActionState();
        return true;
      },
      error: (failure) {
        state = ProfileActionState(errorMessage: failure.message);
        return false;
      },
    );
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isLoading) return false;
    state = const ProfileActionState(isLoading: true);
    final result = await ref.read(changePasswordUseCaseProvider)(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.when(
      success: (_) {
        state = const ProfileActionState();
        return true;
      },
      error: (failure) {
        state = ProfileActionState(errorMessage: failure.message);
        return false;
      },
    );
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileActionState>(
  ProfileController.new,
);
