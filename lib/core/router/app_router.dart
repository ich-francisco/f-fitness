import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/router/route_names.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_bar.dart';
import 'package:f_fitness/core/widgets/navigation/liquid_nav_item.dart';
import 'package:f_fitness/features/auth/domain/entities/app_user.dart';
import 'package:f_fitness/features/auth/presentation/providers/auth_providers.dart';
import 'package:f_fitness/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:f_fitness/features/auth/presentation/screens/login_screen.dart';
import 'package:f_fitness/features/auth/presentation/screens/register_screen.dart';
import 'package:f_fitness/features/home/presentation/screens/home_screen.dart';
import 'package:f_fitness/features/overview/presentation/screens/overview_screen.dart';
import 'package:f_fitness/features/profile/presentation/screens/change_password_screen.dart';
import 'package:f_fitness/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:f_fitness/features/profile/presentation/screens/profile_screen.dart';
import 'package:f_fitness/features/training/presentation/screens/training_screen.dart';
import 'package:f_fitness/features/workout_lists/presentation/screens/workout_list_detail_screen.dart';
import 'package:f_fitness/features/workout_lists/presentation/screens/workout_list_form_screen.dart';
import 'package:f_fitness/features/workout_lists/presentation/screens/workout_lists_screen.dart';

final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(debugLabel: 'root'),
);

/// Provedor do GoRouter com guarda de autenticação e navegação por abas.
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = ref.watch(rootNavigatorKeyProvider);
  final refreshNotifier = ValueNotifier<int>(0);
  AppUser? currentUser = ref.read(authStateProvider).asData?.value;
  ref.listen<AsyncValue<AppUser?>>(authStateProvider, (_, next) {
    currentUser = next.asData?.value;
    refreshNotifier.value++;
  });
  SchedulerBinding.instance.addPostFrameCallback((_) {
    refreshNotifier.value++;
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: RoutePaths.login,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isLoggedIn = currentUser != null;
      final location = state.uri.path;
      final isAuthRoute =
          location == RoutePaths.login ||
          location == RoutePaths.register ||
          location == RoutePaths.forgotPassword;

      if (!isLoggedIn && !isAuthRoute) {
        return RoutePaths.login;
      }
      if (isLoggedIn && isAuthRoute) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        name: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.lists,
                name: RouteNames.lists,
                builder: (context, state) => const WorkoutListsScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    name: RouteNames.listNew,
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const WorkoutListFormScreen(),
                  ),
                  GoRoute(
                    path: RoutePaths.listDetail,
                    name: RouteNames.listDetail,
                    builder: (context, state) => WorkoutListDetailScreen(
                      listId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        name: RouteNames.listEdit,
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => WorkoutListFormScreen(
                          listId: state.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.train,
                name: RouteNames.train,
                builder: (context, state) => TrainingScreen(
                  initialListId: state.uri.queryParameters['listId'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.overview,
                name: RouteNames.overview,
                builder: (context, state) => const OverviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                name: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: RoutePaths.profileEdit,
                    name: RouteNames.profileEdit,
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: RoutePaths.changePassword,
                    name: RouteNames.changePassword,
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const ChangePasswordScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    LiquidNavItemData(
      label: AppStrings.navHome,
      icon: CupertinoIcons.house,
      activeIcon: CupertinoIcons.house_fill,
    ),
    LiquidNavItemData(
      label: AppStrings.navLists,
      icon: CupertinoIcons.list_bullet,
      activeIcon: CupertinoIcons.list_bullet,
    ),
    LiquidNavItemData(
      label: AppStrings.navTrain,
      icon: CupertinoIcons.flame,
      activeIcon: CupertinoIcons.flame_fill,
    ),
    LiquidNavItemData(
      label: AppStrings.navOverview,
      icon: CupertinoIcons.calendar,
      activeIcon: CupertinoIcons.calendar_today,
    ),
    LiquidNavItemData(
      label: AppStrings.navProfile,
      icon: CupertinoIcons.person,
      activeIcon: CupertinoIcons.person_fill,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: LiquidNavBar(
        items: _items,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
