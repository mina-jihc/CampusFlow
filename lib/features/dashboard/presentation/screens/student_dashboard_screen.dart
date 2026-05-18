import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/app_notification.dart';
import '../../../../data/models/app_user.dart';
import '../../../../data/models/certificate_request.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/theme_provider.dart';
import '../widgets/dashboard_shell.dart';

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<StudentDashboardScreen> createState() =>
      _StudentDashboardScreenState();
}

class _StudentDashboardScreenState
    extends ConsumerState<StudentDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final requestsState = ref.watch(studentRequestsProvider(widget.user.uid));
    final notificationsState = ref.watch(notificationsProvider(widget.user.uid));

    final destinations = <DashboardShellDestination>[
      const DashboardShellDestination(
        label: 'Overview',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      const DashboardShellDestination(
        label: 'Requests',
        icon: Icons.description_outlined,
        selectedIcon: Icons.description_rounded,
      ),
      const DashboardShellDestination(
        label: 'Inbox',
        icon: Icons.notifications_none_rounded,
        selectedIcon: Icons.notifications_rounded,
      ),
    ];

    final pages = <Widget>[
      _StudentOverviewPage(
        user: widget.user,
        requestsState: requestsState,
        onCreateRequest: _openCreateRequestSheet,
      ),
      _StudentRequestsPage(
        requestsState: requestsState,
        onDelete: _deleteRequest,
      ),
      _NotificationsPage(notificationsState: notificationsState),
    ];

    return DashboardShell(
      user: widget.user,
      title: 'Student Dashboard',
      subtitle: 'Track certificate requests, obhodnoi approvals, and campus updates live.',
      currentIndex: _currentIndex,
      destinations: destinations,
      onDestinationSelected: (int value) {
        setState(() => _currentIndex = value);
      },
      actions: <Widget>[
        IconButton.filledTonal(
          tooltip: 'Toggle theme',
          onPressed: _toggleTheme,
          icon: const Icon(Icons.dark_mode_outlined),
        ),
        IconButton.filledTonal(
          tooltip: 'Sign out',
          onPressed: _signOut,
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
      child: pages[_currentIndex],
    );
  }

  Future<void> _openCreateRequestSheet() async {
    String selectedType = AppConstants.certificateTypes.first;
    final noteController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 18,
                top: 18,
              ),
              child: CampusSurfaceCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Create certificate request',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Submit a request and track every status update in real time.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      items:
                          AppConstants.certificateTypes
                              .map(
                                (String type) => DropdownMenuItem<String>(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setModalState(() => selectedType = value);
                        }
                      },
                      decoration: const InputDecoration(
                        hintText: 'Request type',
                        prefixIcon: Icon(Icons.article_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    CampusTextField(
                      controller: noteController,
                      hintText: 'Optional details for staff',
                      prefixIcon: const Icon(Icons.notes_rounded),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 18),
                    CampusPrimaryButton(
                      label: 'Submit request',
                      isLoading: isSubmitting,
                      onPressed: () async {
                        final parentMessenger = ScaffoldMessenger.of(this.context);
                        final bottomSheetNavigator = Navigator.of(context);
                        setModalState(() => isSubmitting = true);
                        try {
                          await ref.read(requestRepositoryProvider).createRequest(
                            studentId: widget.user.uid,
                            studentName: widget.user.name,
                            studentEmail: widget.user.email,
                            type: selectedType,
                            institution: widget.user.institution,
                            note: noteController.text.trim().isEmpty
                                ? null
                                : noteController.text.trim(),
                          );
                          await ref
                              .read(notificationRepositoryProvider)
                              .createNotification(
                                userId: widget.user.uid,
                                title: 'Request submitted',
                                message:
                                    'Your $selectedType has been submitted for review.',
                                kind: 'request_created',
                              );
                          if (!context.mounted) {
                            return;
                          }
                          bottomSheetNavigator.pop();
                          parentMessenger.showSnackBar(
                            const SnackBar(
                              content: Text('Request submitted successfully.'),
                            ),
                          );
                        } catch (error) {
                          if (!context.mounted) {
                            return;
                          }
                          parentMessenger.showSnackBar(
                            SnackBar(content: Text(friendlyErrorMessage(error))),
                          );
                          setModalState(() => isSubmitting = false);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    noteController.dispose();
  }

  Future<void> _deleteRequest(CertificateRequest request) async {
    final shouldDelete =
        await showDialog<bool>(
          context: context,
          builder:
              (BuildContext context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                title: const Text('Delete request'),
                content: Text('Delete ${request.type}? This cannot be undone.'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
        ) ??
        false;

    if (!shouldDelete) {
      return;
    }

    try {
      await ref.read(requestRepositoryProvider).deleteRequest(request.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request deleted.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(friendlyErrorMessage(error))));
    }
  }

  Future<void> _signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    ref.read(selectedCollegeProvider.notifier).state = null;
  }

  void _toggleTheme() {
    final notifier = ref.read(themeModeProvider.notifier);
    final current = ref.read(themeModeProvider);
    notifier.state =
        current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

class _StudentOverviewPage extends StatelessWidget {
  const _StudentOverviewPage({
    required this.user,
    required this.requestsState,
    required this.onCreateRequest,
  });

  final AppUser user;
  final AsyncValue<List<CertificateRequest>> requestsState;
  final VoidCallback onCreateRequest;

  @override
  Widget build(BuildContext context) {
    return requestsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (Object error, StackTrace stackTrace) => EmptyStateCard(
            title: 'Requests unavailable',
            message: friendlyErrorMessage(error),
            icon: Icons.error_outline_rounded,
          ),
      data: (List<CertificateRequest> requests) {
        final requestedCount =
            requests.where((CertificateRequest item) => item.status == RequestStatus.requested).length;
        final acceptedCount =
            requests.where((CertificateRequest item) => item.status == RequestStatus.accepted).length;
        final declinedCount =
            requests.where((CertificateRequest item) => item.status == RequestStatus.declined).length;
        final recentRequests = requests.take(3).toList();

        return ListView(
          children: <Widget>[
            CampusSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Administrative requests without paper queues',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Submit certificates online, monitor every status change, and keep your obhodnoi progress visible in one place.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CampusPrimaryButton(
                    label: 'Create request',
                    icon: Icons.add_circle_outline_rounded,
                    onPressed: onCreateRequest,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                SizedBox(
                  width: 180,
                  child: MetricTile(
                    label: 'Requested',
                    value: '$requestedCount',
                    color: AppColors.warning,
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: MetricTile(
                    label: 'Accepted',
                    value: '$acceptedCount',
                    color: AppColors.success,
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: MetricTile(
                    label: 'Declined',
                    value: '$declinedCount',
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            CampusSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle(
                    title: 'Digital obhodnoi',
                    subtitle:
                        'Each department updates your clearance status live. The structure is ready for future QR verification.',
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children:
                        user.clearance.entries.map((MapEntry<String, ClearanceCheckpoint> entry) {
                          final checkpoint = entry.value;
                          return SizedBox(
                            width: 220,
                            child: CampusSurfaceCard(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _departmentLabel(entry.key),
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  StatusBadge(
                                    label: checkpoint.status.label,
                                    color: checkpoint.status == ClearanceStatus.approved
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                  if (checkpoint.updatedAt != null) ...<Widget>[
                                    const SizedBox(height: 10),
                                    Text(
                                      'Updated ${formatDateTime(checkpoint.updatedAt!)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            CampusSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle(
                    title: 'Recent requests',
                    subtitle: 'Your latest certificate submissions and their current status.',
                  ),
                  const SizedBox(height: 18),
                  if (recentRequests.isEmpty)
                    const EmptyStateCard(
                      title: 'No requests yet',
                      message: 'Create your first certificate request to start tracking it here.',
                      icon: Icons.description_outlined,
                    )
                  else
                    ...recentRequests.map(
                      (CertificateRequest request) =>
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _RequestTile(request: request),
                          ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StudentRequestsPage extends StatelessWidget {
  const _StudentRequestsPage({
    required this.requestsState,
    required this.onDelete,
  });

  final AsyncValue<List<CertificateRequest>> requestsState;
  final Future<void> Function(CertificateRequest request) onDelete;

  @override
  Widget build(BuildContext context) {
    return requestsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (Object error, StackTrace stackTrace) => EmptyStateCard(
            title: 'Requests unavailable',
            message: friendlyErrorMessage(error),
            icon: Icons.error_outline_rounded,
          ),
      data: (List<CertificateRequest> requests) {
        if (requests.isEmpty) {
          return const EmptyStateCard(
            title: 'No certificate requests',
            message:
                'Once you submit a request, live tracking will appear here.',
            icon: Icons.assignment_outlined,
          );
        }
        return ListView.separated(
          itemCount: requests.length,
          separatorBuilder:
              (BuildContext context, int index) => const SizedBox(height: 14),
          itemBuilder: (BuildContext context, int index) {
            final request = requests[index];
            return Stack(
              children: <Widget>[
                _RequestTile(request: request),
                Positioned(
                  top: 14,
                  right: 14,
                  child: IconButton(
                    tooltip: 'Delete request',
                    onPressed: () => onDelete(request),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _NotificationsPage extends StatelessWidget {
  const _NotificationsPage({required this.notificationsState});

  final AsyncValue<List<AppNotification>> notificationsState;

  @override
  Widget build(BuildContext context) {
    return notificationsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (Object error, StackTrace stackTrace) => EmptyStateCard(
            title: 'Notifications unavailable',
            message: friendlyErrorMessage(error),
            icon: Icons.error_outline_rounded,
          ),
      data: (List<AppNotification> notifications) {
        if (notifications.isEmpty) {
          return const EmptyStateCard(
            title: 'Inbox is quiet',
            message: 'Request decisions and announcements will appear here.',
            icon: Icons.notifications_none_rounded,
          );
        }
        return ListView.separated(
          itemCount: notifications.length,
          separatorBuilder:
              (BuildContext context, int index) => const SizedBox(height: 14),
          itemBuilder: (BuildContext context, int index) {
            final notification = notifications[index];
            return CampusSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          notification.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        formatDateTime(notification.createdAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(notification.message),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request});

  final CertificateRequest request;

  @override
  Widget build(BuildContext context) {
    return CampusSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  request.type,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusBadge(
                label: request.status.label,
                color: _requestStatusColor(request.status),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Submitted ${formatDateTime(request.createdAt)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if ((request.note ?? '').isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(request.note!),
          ],
        ],
      ),
    );
  }
}

Color _requestStatusColor(RequestStatus status) {
  switch (status) {
    case RequestStatus.requested:
      return AppColors.warning;
    case RequestStatus.accepted:
      return AppColors.success;
    case RequestStatus.declined:
      return AppColors.error;
  }
}

String _departmentLabel(String key) {
  switch (key) {
    case 'library':
      return 'Library';
    case 'accounting':
      return 'Accounting';
    case 'administration':
      return 'Administration';
    default:
      return key;
  }
}
