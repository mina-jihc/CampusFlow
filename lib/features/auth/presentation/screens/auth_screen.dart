import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/college.dart';
import '../../../../providers/app_providers.dart';

enum _AuthMode { signIn, register }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, required this.college});

  final College college;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  _AuthMode _mode = _AuthMode.signIn;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = _mode == _AuthMode.register;

    return Scaffold(
      body: CampusBackdrop(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Welcome to CampusFlow',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${widget.college.name} is connected and ready for live administrative workflows.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      Chip(
                        avatar: const Icon(Icons.verified_user_outlined, size: 18),
                        label: const Text('Institution-only access'),
                      ),
                      Chip(
                        avatar: const Icon(Icons.alternate_email_rounded, size: 18),
                        label: Text(AppConstants.allowedEmailDomain),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CampusSurfaceCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SegmentedButton<_AuthMode>(
                            selected: <_AuthMode>{_mode},
                            showSelectedIcon: false,
                            segments: const <ButtonSegment<_AuthMode>>[
                              ButtonSegment<_AuthMode>(
                                value: _AuthMode.signIn,
                                label: Text('Sign In'),
                              ),
                              ButtonSegment<_AuthMode>(
                                value: _AuthMode.register,
                                label: Text('Create Account'),
                              ),
                            ],
                            onSelectionChanged: (Set<_AuthMode> selection) {
                              setState(() => _mode = selection.first);
                            },
                          ),
                          const SizedBox(height: 22),
                          if (isRegister) ...<Widget>[
                            CampusTextField(
                              controller: _nameController,
                              hintText: 'Full name',
                              prefixIcon: const Icon(Icons.person_outline_rounded),
                              validator: (String? value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Enter your full name.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                          ],
                          CampusTextField(
                            controller: _emailController,
                            hintText: 'Institutional email',
                            prefixIcon: const Icon(Icons.mail_outline_rounded),
                            keyboardType: TextInputType.emailAddress,
                            validator:
                                (String? value) =>
                                    validateInstitutionalEmail(value ?? ''),
                          ),
                          const SizedBox(height: 14),
                          CampusTextField(
                            controller: _passwordController,
                            hintText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            obscureText: true,
                            validator: (String? value) {
                              if ((value ?? '').length < 6) {
                                return 'Password must be at least 6 characters.';
                              }
                              return null;
                            },
                          ),
                          if (isRegister) ...<Widget>[
                            const SizedBox(height: 14),
                            CampusTextField(
                              controller: _confirmPasswordController,
                              hintText: 'Confirm password',
                              prefixIcon: const Icon(Icons.lock_person_outlined),
                              obscureText: true,
                              validator: (String? value) {
                                if (value != _passwordController.text) {
                                  return 'Passwords do not match.';
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 20),
                          CampusPrimaryButton(
                            label:
                                isRegister
                                    ? 'Create account'
                                    : 'Continue to dashboard',
                            isLoading: _isLoading,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _isGoogleLoading ? null : _continueWithGoogle,
                            icon:
                                _isGoogleLoading
                                    ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Icon(Icons.g_mobiledata_rounded, size: 28),
                            label: const Text('Continue with Google'),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            isRegister
                                ? 'After registration, we will ask you to verify your email and choose your campus role.'
                                : 'Sign in with your institutional account to access your requests and approvals.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color:
                                  Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () {
                      ref.read(selectedCollegeProvider.notifier).state = null;
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Choose another college'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      if (_mode == _AuthMode.signIn) {
        await authRepository.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await authRepository.registerWithEmail(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification email sent. Confirm your inbox to continue.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _continueWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }
}
