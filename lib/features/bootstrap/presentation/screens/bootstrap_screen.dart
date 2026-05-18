import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/app_user.dart';
import '../../../../providers/app_providers.dart';
import '../../../auth/presentation/screens/auth_screen.dart';
import '../../../auth/presentation/screens/email_verification_screen.dart';
import '../../../auth/presentation/screens/role_selection_screen.dart';
import '../../../college_selection/presentation/screens/college_selection_screen.dart';
import '../../../dashboard/presentation/screens/staff_dashboard_screen.dart';
import '../../../dashboard/presentation/screens/student_dashboard_screen.dart';

class BootstrapScreen extends ConsumerStatefulWidget {
  const BootstrapScreen({super.key});

  @override
  ConsumerState<BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends ConsumerState<BootstrapScreen> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(collegeRepositoryProvider).seedColleges());
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) {
        return;
      }
      setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const _SplashView();
    }

    final authState = ref.watch(authStateChangesProvider);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: authState.when(
        loading: () => const _SplashView(message: 'Restoring your session'),
        error:
            (Object error, StackTrace stackTrace) => _StateErrorView(
              message: friendlyErrorMessage(error),
            ),
        data: (user) {
          if (user == null) {
            final selectedCollege = ref.watch(selectedCollegeProvider);
            return selectedCollege == null
                ? const CollegeSelectionScreen()
                : AuthScreen(college: selectedCollege);
          }

          if (!isInstitutionalEmail(user.email ?? '')) {
            Future<void>.microtask(() async {
              await ref.read(authRepositoryProvider).signOut();
              ref.read(selectedCollegeProvider.notifier).state = null;
            });
            return const _SplashView(message: 'Checking account access');
          }

          if (ref.read(authRepositoryProvider).isPasswordUser(user) &&
              !user.emailVerified) {
            return const EmailVerificationScreen();
          }

          final profileState = ref.watch(currentUserProfileProvider(user.uid));
          return profileState.when(
            loading: () => const _SplashView(message: 'Loading your dashboard'),
            error:
                (Object error, StackTrace stackTrace) => _StateErrorView(
                  message: friendlyErrorMessage(error),
                ),
            data: (profile) {
              if (profile == null) {
                return const RoleSelectionScreen();
              }
              return profile.role == UserRole.student
                  ? StudentDashboardScreen(user: profile)
                  : StaffDashboardScreen(user: profile);
            },
          );
        },
      ),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView({this.message = 'Digitizing campus workflows'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: CampusBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0xFF2563EB), Color(0xFF0F172A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.account_tree_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'CampusFlow',
                  style: textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StateErrorView extends ConsumerWidget {
  const _StateErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CampusBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: CampusSurfaceCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.error_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                    size: 42,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Something needs attention',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  CampusPrimaryButton(
                    label: 'Restart session',
                    onPressed: () async {
                      await ref.read(authRepositoryProvider).signOut();
                      ref.read(selectedCollegeProvider.notifier).state = null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
