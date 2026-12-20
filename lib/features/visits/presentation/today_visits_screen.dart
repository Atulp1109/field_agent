import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/visit.dart';
import 'visit_form_screen.dart';
import 'visits_bloc.dart';

class TodayVisitsScreen extends StatelessWidget {
  const TodayVisitsScreen({super.key});

  Future<void> _addVisit(BuildContext context) async {
    final result = await _openVisitForm(context);
    if (result != null && context.mounted) {
      context.read<VisitsBloc>().add(VisitAdded(
            shopName: result.shopName,
            outcome: result.outcome,
            note: result.note,
            photoPath: result.photoPath,
          ));
    }
  }

  Future<({String shopName, VisitOutcome outcome, String note, String? photoPath})?>
      _openVisitForm(BuildContext context, [Visit? visit]) {
    return Navigator.push<
        ({String shopName, VisitOutcome outcome, String note, String? photoPath})>(
      context,
      MaterialPageRoute(builder: (_) => VisitFormScreen(visit: visit)),
    );
  }

  Future<void> _editVisit(BuildContext context, Visit visit) async {
    final result = await _openVisitForm(context, visit);
    if (result != null && context.mounted) {
      context.read<VisitsBloc>().add(VisitUpdated(
            id: visit.id,
            shopName: result.shopName,
            outcome: result.outcome,
            note: result.note,
            photoPath: result.photoPath,
          ));
    }
  }

  Future<void> _deleteVisit(BuildContext context, Visit visit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete visit?'),
        content: Text('Remove the visit to ${visit.shopName} from this phone?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<VisitsBloc>().add(VisitDeleted(visit.id));
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VisitsBloc, VisitsState>(
        builder: (context, state) {
          final visits = state.todayVisits;
          final synced =
              visits.where((visit) => visit.syncStatus == SyncStatus.synced).length;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Field notes'),
              actions: [
                IconButton(
                  tooltip: 'Retry unsynced visits',
                  onPressed: state.loading
                      ? null
                      : () => context
                          .read<VisitsBloc>()
                          .add(const RetryVisitsSync()),
                  icon: const Icon(Icons.sync),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: state.saving ? null : () => _addVisit(context),
              icon: const Icon(Icons.add),
              label: const Text('Log visit'),
            ),
            body: SafeArea(
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : visits.isEmpty
                      ? _EmptyState(onAdd: () => _addVisit(context))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 8, 20, 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Today',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Text(
                                    '${visits.length} ${visits.length == 1 ? 'visit' : 'visits'}',
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: _SyncSummary(
                                  synced: synced, total: visits.length),
                            ),
                            if (state.error != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                                child: Text(
                                  state.error!,
                                  style: TextStyle(
                                      color: Theme.of(context).colorScheme.error),
                                ),
                              ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                    16, 0, 16, 100),
                                itemCount: visits.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final visit = visits[index];
                                  return _VisitCard(
                                    visit: visit,
                                    onEdit: () => _editVisit(context, visit),
                                    onDelete: () => _deleteVisit(context, visit),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
            ),
          );
        },
      );
}

class _SyncSummary extends StatelessWidget {
  const _SyncSummary({required this.synced, required this.total});

  final int synced;
  final int total;

  @override
  Widget build(BuildContext context) {
    final allSynced = synced == total;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            allSynced ? const Color(0xFFE8F4ED) : const Color(0xFFFFF2D9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            allSynced ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined,
            color: allSynced
                ? const Color(0xFF23734B)
                : const Color(0xFF9A6500),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              allSynced ? 'All visits backed up' : '$synced of $total visits synced',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (!allSynced)
            const Text('Saved on phone', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.onEdit,
    required this.onDelete,
  });

  final Visit visit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (visit.outcome) {
      VisitOutcome.sale => (
          'Order placed',
          Icons.check_circle_outline,
          const Color(0xFF23734B)
        ),
      VisitOutcome.followUp =>
        ('Follow up', Icons.schedule, const Color(0xFF9A6500)),
      VisitOutcome.noOrder => (
          'No order',
          Icons.remove_circle_outline,
          const Color(0xFF66716B)
        ),
    };
    final time = TimeOfDay.fromDateTime(visit.visitedAt).format(context);
    final (syncLabel, syncIcon, syncColor) = switch (visit.syncStatus) {
      SyncStatus.synced =>
        ('Synced', Icons.cloud_done_outlined, const Color(0xFF23734B)),
      SyncStatus.pending => (
          'Waiting to sync',
          Icons.cloud_upload_outlined,
          const Color(0xFF9A6500)
        ),
      SyncStatus.failed => (
          'Sync failed · tap sync to retry',
          Icons.cloud_off_outlined,
          const Color(0xFFB43B30)
        ),
    };
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE7EBE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    visit.shopName,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(time, style: Theme.of(context).textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(icon, size: 17, color: color),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              ],
            ),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(visit.note, style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (visit.photoPath != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(visit.photoPath!),
                  width: double.infinity,
                  height: 170,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(syncIcon, size: 16, color: syncColor),
                const SizedBox(width: 6),
                Text(
                  syncLabel,
                  style: TextStyle(
                      color: syncColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit visit',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete visit',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                    color: Color(0xFFE8F4ED), shape: BoxShape.circle),
                child: const Icon(Icons.storefront_outlined,
                    size: 36, color: Color(0xFF23734B)),
              ),
              const SizedBox(height: 20),
              Text(
                'Your day starts here',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Log each shop visit as you go. Your notes stay on this phone, even when you’re offline.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Log your first visit'),
              ),
            ],
          ),
        ),
      );
}
