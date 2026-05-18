import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/app_user.dart';
import '../../../../data/models/certificate_request.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/theme_provider.dart';
import '../widgets/dashboard_shell.dart';

class StaffDashboardScreen extends ConsumerStatefulWidget {
  const StaffDashboardScreen({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<StaffDashboardScreen> createState() =>
      _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends ConsumerState<StaffDashboardScreen> {
  int _currentIndex = 0;
  String? _workingRequestId;
  String? _workingStudentId;
  bool _isBroadcasting = false;
  final TextEditingController _announcementTitleController =
      TextEditingController();
  final TextEditingController _announcementMessageController =
      TextEditingController();

  @override
  void dispose() {
    _announcementTitleController.dispose();
    _announcementMessageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestsState = ref.watch(
      institutionRequestsProvider(widget.user.institution),
    );
    final studentsState = ref.watch(studentsProvider(widget.user.institution));

    final destinations = <DashboardShellDestination>[
      const DashboardShellDestination(
        label: 'Queue',
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check_rounded,
      ),
      const DashboardShellDestination(
        label: 'Clearances',
        icon: Icons.how_to_reg_outlined,
        selectedIcon: Icons.how_to_reg_rounded,
      ),
      const DashboardShellDestination(
        label: 'Broadcast',
        icon: Icons.campaign_outlined,
        selectedIcon: Icons.campaign_rounded,
      ),
    ];

    final pages = <Widget>[
      _RequestQueuePage(
        requestsState: requestsState,
        workingRequestId: _workingRequestId,
        onChangeStatus: _changeRequestStatus,
        onNotifyReady: _notifyReady,
        onDelete: _deleteRequest,
      ),
      _ClearanceManagementPage(
        user: widget.user,
        studentsState: studentsState,
        workingStudentId: _workingStudentId,
        onToggleClearance: _toggleClearance,
      ),
      _BroadcastPage(
        titleController: _announcementTitleController,
        messageController: _announcementMessageController,
        isBroadcasting: _isBroadcasting,
        onSend: _sendAnnouncement,
      ),
    ];

    return DashboardShell(
      user: widget.user,
      title: '${widget.user.role.label} Workspace',
      subtitle: 'Review certificate requests, clear obhodnoi checkpoints, and keep students informed.',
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

  Future<void> _changeRequestStatus(
    CertificateRequest request,
    RequestStatus status,
  ) async {
    setState(() => _workingRequestId = request.id);
    try {
      await ref.read(requestRepositoryProvider).updateStatus(
        requestId: request.id,
        status: status,
        handledByRole: widget.user.role.key,
      );
      await ref.read(notificationRepositoryProvider).notifyRequestStatus(
        request: request,
        status: status,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${request.type} marked ${status.label}.')),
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
        setState(() => _workingRequestId = null);
      }
    }
  }

  Future<void> _notifyReady(CertificateRequest request) async {
    setState(() => _workingRequestId = request.id);
    try {
      await ref.read(notificationRepositoryProvider).notifyDocumentReady(request);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student notified that the document is ready.')),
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
        setState(() => _workingRequestId = null);
      }
    }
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
                content: Text('Delete ${request.type} for ${request.studentName}?'),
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
    setState(() => _workingRequestId = request.id);
    try {
      await ref.read(requestRepositoryProvider).deleteRequest(request.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Request deleted.')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(friendlyErrorMessage(error))));
    } finally {
      if (mounted) {
        setState(() => _workingRequestId = null);
      }
    }
  }

  Future<void> _toggleClearance(AppUser student) async {
    final department = widget.user.role.departmentKey;
    if (department == null) {
      return;
    }
    final currentStatus =
        student.clearance[department]?.status ?? ClearanceStatus.pending;
    final nextStatus =
        currentStatus == ClearanceStatus.approved
            ? ClearanceStatus.pending
            : ClearanceStatus.approved;
    setState(() => _workingStudentId = student.uid);
    try {
      await ref.read(userRepositoryProvider).updateClearance(
        studentId: student.uid,
        department: department,
        status: nextStatus,
        actorRole: widget.user.role,
      );
      await ref.read(notificationRepositoryProvider).createNotification(
        userId: student.uid,
        title: '${_departmentLabel(department)} clearance updated',
        message:
            '${_departmentLabel(department)} is now ${nextStatus.label.toLowerCase()}.',
        kind: 'clearance',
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
        setState(() => _workingStudentId = null);
      }
    }
  }

  Future<void> _sendAnnouncement() async {
    final title = _announcementTitleController.text.trim();
    final message = _announcementMessageController.text.trim();
    if (title.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both a title and a message.')),
      );
      return;
    }

    setState(() => _isBroadcasting = true);
    try {
      final students =
          await ref.read(userRepositoryProvider).fetchStudents(widget.user.institution);
      if (students.isEmpty) {
        throw Exception('No student profiles are available for announcements yet.');
      }
      await ref.read(notificationRepositoryProvider).sendAnnouncement(
        recipients: students,
        title: title,
        message: message,
      );
      _announcementTitleController.clear();
      _announcementMessageController.clear();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Announcement sent to ${students.length} students.')),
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
        setState(() => _isBroadcasting = false);
      }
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

class _RequestQueuePage extends StatelessWidget {
  const _RequestQueuePage({
    required this.requestsState,
    required this.workingRequestId,
    required this.onChangeStatus,
    required this.onNotifyReady,
    required this.onDelete,
  });

  final AsyncValue<List<CertificateRequest>> requestsState;
  final String? workingRequestId;
  final Future<void> Function(CertificateRequest request, RequestStatus status)
  onChangeStatus;
  final Future<void> Function(CertificateRequest request) onNotifyReady;
  final Future<void> Function(CertificateRequest request) onDelete;

  @override
  Widget build(BuildContext context) {
    return requestsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (Object error, StackTrace stackTrace) => EmptyStateCard(
            title: 'Queue unavailable',
            message: friendlyErrorMessage(error),
            icon: Icons.error_outline_rounded,
          ),
      data: (List<CertificateRequest> requests) {
        final requested =
            requests.where((CertificateRequest item) => item.status == RequestStatus.requested).length;
        final accepted =
            requests.where((CertificateRequest item) => item.status == RequestStatus.accepted).length;
        final declined =
            requests.where((CertificateRequest item) => item.status == RequestStatus.declined).length;

        if (requests.isEmpty) {
          return const EmptyStateCard(
            title: 'No requests in queue',
            message: 'New student submissions will appear here in real time.',
            icon: Icons.inbox_outlined,
          );
        }

        return ListView(
          children: <Widget>[
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                SizedBox(
                  width: 180,
                  child: MetricTile(
                    label: 'Requested',
                    value: '$requested',
                    color: AppColors.warning,
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: MetricTile(
                    label: 'Accepted',
                    value: '$accepted',
                    color: AppColors.success,
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: MetricTile(
                    label: 'Declined',
                    value: '$declined',
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ...requests.map((CertificateRequest request) {
              final isWorking = workingRequestId == request.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: CampusSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  request.type,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${request.studentName} • ${request.studentEmail}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatDateTime(request.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: request.status.label,
                            color: _requestStatusColor(request.status),
                          ),
                        ],
                      ),
                      if ((request.note ?? '').isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(request.note!),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          FilledButton.tonal(
                            onPressed:
                                isWorking
                                    ? null
                                    : () => onChangeStatus(
                                      request,
                                      RequestStatus.accepted,
                                    ),
                            child: const Text('Accept'),
                          ),
                          FilledButton.tonal(
                            onPressed:
                                isWorking
                                    ? null
                                    : () => onChangeStatus(
                                      request,
                                      RequestStatus.declined,
                                    ),
                            child: const Text('Decline'),
                          ),
                          OutlinedButton(
                            onPressed:
                                isWorking || request.status != RequestStatus.accepted
                                    ? null
                                    : () => onNotifyReady(request),
                            child: const Text('Notify ready'),
                          ),
                          TextButton(
                            onPressed: isWorking ? null : () => onDelete(request),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _ClearanceManagementPage extends StatelessWidget {
  const _ClearanceManagementPage({
    required this.user,
    required this.studentsState,
    required this.workingStudentId,
    required this.onToggleClearance,
  });

  final AppUser user;
  final AsyncValue<List<AppUser>> studentsState;
  final String? workingStudentId;
  final Future<void> Function(AppUser student) onToggleClearance;

  @override
  Widget build(BuildContext context) {
    return studentsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (Object error, StackTrace stackTrace) => EmptyStateCard(
            title: 'Students unavailable',
            message: friendlyErrorMessage(error),
            icon: Icons.error_outline_rounded,
          ),
      data: (List<AppUser> students) {
        if (students.isEmpty) {
          return const EmptyStateCard(
            title: 'No student profiles yet',
            message:
                'Students will appear here once they complete registration.',
            icon: Icons.groups_2_outlined,
          );
        }
        final department = user.role.departmentKey!;
        return ListView.separated(
          itemCount: students.length,
          separatorBuilder:
              (BuildContext context, int index) => const SizedBox(height: 14),
          itemBuilder: (BuildContext context, int index) {
            final student = students[index];
            final checkpoint =
                student.clearance[department] ??
                defaultClearance()[department]!;
            final isWorking = workingStudentId == student.uid;

            return CampusSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              student.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(student.email),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: checkpoint.status.label,
                        color:
                            checkpoint.status == ClearanceStatus.approved
                                ? AppColors.success
                                : AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        student.clearance.entries.map((MapEntry<String, ClearanceCheckpoint> entry) {
                          final item = entry.value;
                          return StatusBadge(
                            label: '${_departmentLabel(entry.key)}: ${item.status.label}',
                            color:
                                item.status == ClearanceStatus.approved
                                    ? AppColors.success
                                    : AppColors.warning,
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: isWorking ? null : () => onToggleClearance(student),
                    child: Text(
                      checkpoint.status == ClearanceStatus.approved
                          ? 'Mark pending'
                          : 'Approve ${_departmentLabel(department)}',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _BroadcastPage extends StatelessWidget {
  const _BroadcastPage({
    required this.titleController,
    required this.messageController,
    required this.isBroadcasting,
    required this.onSend,
  });

  final TextEditingController titleController;
  final TextEditingController messageController;
  final bool isBroadcasting;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        CampusSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Announcement broadcast',
                subtitle:
                    'Send updates to all student inboxes for deadlines, document pickup, or operational changes.',
              ),
              const SizedBox(height: 18),
              CampusTextField(
                controller: titleController,
                hintText: 'Announcement title',
                prefixIcon: const Icon(Icons.campaign_outlined),
              ),
              const SizedBox(height: 14),
              CampusTextField(
                controller: messageController,
                hintText: 'Announcement message',
                prefixIcon: const Icon(Icons.edit_note_rounded),
                maxLines: 5,
              ),
              const SizedBox(height: 18),
              CampusPrimaryButton(
                label: 'Send announcement',
                isLoading: isBroadcasting,
                onPressed: onSend,
              ),
            ],
          ),
        ),
      ],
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
