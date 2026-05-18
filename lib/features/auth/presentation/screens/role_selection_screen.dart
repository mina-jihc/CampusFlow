import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/app_user.dart';
import '../../../../providers/app_providers.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  UserRole? _selectedRole;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepositoryProvider).currentUser;
    _nameController = TextEditingController(
      text: user?.displayName?.trim().isNotEmpty == true
          ? user!.displayName!.trim()
          : (user?.email?.split('@').first ?? ''),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.read(authRepositoryProvider).currentUser;
    final college =
        ref.watch(selectedCollegeProvider)?.name ??
        AppConstants.supportedCollegeName;

    return Scaffold(
      body: CampusBackdrop(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Set up your role',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Choose the role that matches how you work inside $college. This controls dashboard access and permissions.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    CampusSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          CampusTextField(
                            controller: _nameController,
                            hintText: 'Full name',
                            prefixIcon: const Icon(Icons.person_outline_rounded),
                            validator: (String? value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Enter your name.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Choose role',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children:
                                UserRole.values.map((UserRole role) {
                                  final isSelected = _selectedRole == role;
                                  return _RoleOptionCard(
                                    role: role,
                                    isSelected: isSelected,
                                    onTap: () => setState(() => _selectedRole = role),
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 22),
                          CampusPrimaryButton(
                            label: 'Continue to dashboard',
                            isLoading: _isSaving,
                            onPressed:
                                authUser == null
                                    ? null
                                    : () => _saveProfile(authUser.uid, authUser.email ?? ''),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile(String uid, String email) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a role to continue.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final institution =
          ref.read(selectedCollegeProvider)?.name ??
          AppConstants.supportedCollegeName;
      await ref.read(userRepositoryProvider).createProfile(
        uid: uid,
        name: _nameController.text.trim(),
        email: email,
        role: _selectedRole!,
        institution: institution,
        avatar: '',
      );
      await ref.read(notificationRepositoryProvider).createNotification(
        userId: uid,
        title: 'Welcome to CampusFlow',
        message:
            'Your workspace is ready. Track requests, obhodnoi approvals, and announcements in one place.',
        kind: 'welcome',
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(friendlyErrorMessage(error))));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  final UserRole role;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final descriptions = <UserRole, String>{
      UserRole.student: 'Create and track certificates, notifications, and obhodnoi status.',
      UserRole.accountant: 'Moderate requests and approve accounting clearance.',
      UserRole.librarian: 'Handle student requests and library obhodnoi approvals.',
      UserRole.vicePrincipal: 'Oversee requests, announcements, and administration clearance.',
    };

    return SizedBox(
      width: 320,
      child: CampusSurfaceCard(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.zero,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border:
                isSelected
                    ? Border.all(color: Theme.of(context).colorScheme.primary, width: 1.4)
                    : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    switch (role) {
                      UserRole.student => Icons.school_outlined,
                      UserRole.accountant => Icons.account_balance_wallet_outlined,
                      UserRole.librarian => Icons.local_library_outlined,
                      UserRole.vicePrincipal => Icons.admin_panel_settings_outlined,
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      role.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF2563EB)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                descriptions[role]!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
