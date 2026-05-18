import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/college.dart';
import '../../../../providers/app_providers.dart';

class CollegeSelectionScreen extends ConsumerStatefulWidget {
  const CollegeSelectionScreen({super.key});

  @override
  ConsumerState<CollegeSelectionScreen> createState() =>
      _CollegeSelectionScreenState();
}

class _CollegeSelectionScreenState
    extends ConsumerState<CollegeSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_refreshSearch);
  }

  @override
  void dispose() {
    _searchController.removeListener(_refreshSearch);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collegesState = ref.watch(collegesProvider);
    final query = _searchController.text.trim().toLowerCase();

    return Scaffold(
      body: CampusBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Choose your college',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'CampusFlow currently supports Kazakhstan colleges, with full live workflows enabled for Jambyl Innovation High College.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                CampusTextField(
                  controller: _searchController,
                  hintText: 'Search your college',
                  prefixIcon: const Icon(Icons.search_rounded),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: collegesState.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error:
                        (Object error, StackTrace stackTrace) => const EmptyStateCard(
                          title: 'Colleges unavailable',
                          message:
                              'We could not load the college directory right now.',
                          icon: Icons.school_outlined,
                        ),
                    data: (List<College> colleges) {
                      final filtered =
                          colleges.where((College college) {
                            if (query.isEmpty) {
                              return true;
                            }
                            return college.name.toLowerCase().contains(query);
                          }).toList();

                      if (filtered.isEmpty) {
                        return const EmptyStateCard(
                          title: 'No colleges found',
                          message:
                              'Try a different search term to find your institution.',
                          icon: Icons.search_off_rounded,
                        );
                      }

                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder:
                            (BuildContext context, int index) =>
                                const SizedBox(height: 14),
                        itemBuilder: (BuildContext context, int index) {
                          final college = filtered[index];
                          return CampusSurfaceCard(
                            onTap: () => _onCollegeTap(context, college),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                      colors: <Color>[
                                        Color(0xFF2563EB),
                                        Color(0xFF0F172A),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    college.logo,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        college.name,
                                        style:
                                            Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        college.isAvailable
                                            ? 'Live workflows available now'
                                            : 'Rollout planned in the next expansion phase',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color:
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                StatusBadge(
                                  label:
                                      college.isAvailable
                                          ? 'Available'
                                          : 'Soon',
                                  color:
                                      college.isAvailable
                                          ? const Color(0xFF22C55E)
                                          : const Color(0xFFF59E0B),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onCollegeTap(BuildContext context, College college) async {
    if (college.isAvailable) {
      ref.read(selectedCollegeProvider.notifier).state = college;
      return;
    }

    await showDialog<void>(
      context: context,
      builder:
          (BuildContext context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: const Text('Coming soon'),
            content: const Text(AppConstants.comingSoonMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _refreshSearch() {
    if (mounted) {
      setState(() {});
    }
  }
}
