import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/admin_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/transport_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../transport/domain/line_model.dart';
import '../../domain/models/admin_broadcast_model.dart';

/// Admin screen to broadcast push announcements and view delivery history.
class AdminNotificationCenterScreen extends ConsumerStatefulWidget {
  const AdminNotificationCenterScreen({super.key});

  @override
  ConsumerState<AdminNotificationCenterScreen> createState() =>
      _AdminNotificationCenterScreenState();
}

class _AdminNotificationCenterScreenState
    extends ConsumerState<AdminNotificationCenterScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  BroadcastAudience _selectedAudience = BroadcastAudience.all;
  String? _selectedLineId;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _titleController.addListener(_onTextChanged);
    _bodyController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.removeListener(_onTextChanged);
    _bodyController.removeListener(_onTextChanged);
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final lines = ref.read(linesProvider).asData?.value ?? [];
    final selectedLine = _selectedAudience == BroadcastAudience.line && _selectedLineId != null
        ? lines.firstWhere(
            (l) => l.id == _selectedLineId,
            orElse: () => LineModel(
              id: _selectedLineId!,
              name: _selectedLineId!,
              code: '',
              transportType: lines.isNotEmpty ? lines.first.transportType : null as dynamic,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          )
        : null;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmBroadcastTitle),
        content: Text(l10n.confirmBroadcastMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirm_send_broadcast'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: Text(l10n.sendBroadcast),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSending = true);

    try {
      final currentUser = ref.read(currentUserProvider).asData?.value;
      final adminId = currentUser?.id ?? 'admin';
      final adminName = currentUser?.displayName ?? 'Admin';

      final broadcast = AdminBroadcastModel(
        id: '',
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        audience: _selectedAudience,
        lineId: selectedLine?.id,
        lineCode: selectedLine?.code,
        lineName: selectedLine?.name,
        transportType: selectedLine?.transportType,
        sentBy: adminId,
        sentByName: adminName,
        sentAt: DateTime.now(),
        status: 'sent',
      );

      await ref
          .read(adminServiceProvider)
          .createBroadcastNotification(broadcast);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.broadcastSentSuccess),
            backgroundColor: Colors.green.shade700,
          ),
        );

        _titleController.clear();
        _bodyController.clear();
        setState(() {
          _selectedAudience = BroadcastAudience.all;
          _selectedLineId = null;
        });

        // Switch to history tab
        _tabController.animateTo(0);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminNotificationCenter),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              key: const Key('tab_broadcast_history'),
              icon: const Icon(Icons.history_rounded),
              text: l10n.history,
            ),
            Tab(
              key: const Key('tab_new_broadcast'),
              icon: const Icon(Icons.campaign_rounded),
              text: l10n.newBroadcast,
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHistoryTab(l10n, theme),
          _buildComposerTab(l10n, theme),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(AppLocalizations l10n, ThemeData theme) {
    final broadcastsAsync = ref.watch(adminBroadcastsProvider);

    return broadcastsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
      data: (broadcasts) {
        if (broadcasts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    size: 64,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noBroadcasts,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: broadcasts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final b = broadcasts[index];
            final audienceLabel = switch (b.audience) {
              BroadcastAudience.line =>
                b.lineName != null ? '${b.lineCode} • ${b.lineName}' : l10n.audienceLine,
              BroadcastAudience.transportType =>
                b.transportType != null ? b.transportType!.name.toUpperCase() : 'Type',
              BroadcastAudience.all => l10n.audienceAll,
            };

            return Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: theme.colorScheme.primary.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: b.audience == BroadcastAudience.all
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                b.audience == BroadcastAudience.all
                                    ? Icons.public_rounded
                                    : Icons.alt_route_rounded,
                                size: 14,
                                color: b.audience == BroadcastAudience.all
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSecondaryContainer,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                audienceLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: b.audience == BroadcastAudience.all
                                      ? theme.colorScheme.onPrimaryContainer
                                      : theme.colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${b.sentAt.day.toString().padLeft(2, '0')}/${b.sentAt.month.toString().padLeft(2, '0')} ${b.sentAt.hour.toString().padLeft(2, '0')}:${b.sentAt.minute.toString().padLeft(2, '0')}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '📢 ${b.title}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b.body,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: Colors.green.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.deliveredCount(b.successCount),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.green.shade800,
                          ),
                        ),
                        if (b.failureCount > 0) ...[
                          const SizedBox(width: 12),
                          Icon(
                            Icons.error_outline,
                            size: 14,
                            color: Colors.red.shade700,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.failedCount(b.failureCount),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade800,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Expanded(
                          child: Text(
                            l10n.submittedBy(b.sentByName),
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildComposerTab(AppLocalizations l10n, ThemeData theme) {
    final linesAsync = ref.watch(linesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Audience selection
            Text(
              l10n.broadcastAudience,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<BroadcastAudience>(
              segments: [
                ButtonSegment(
                  value: BroadcastAudience.all,
                  icon: const Icon(Icons.people_alt_rounded),
                  label: Text(l10n.audienceAll),
                ),
                ButtonSegment(
                  value: BroadcastAudience.line,
                  icon: const Icon(Icons.directions_bus_rounded),
                  label: Text(l10n.audienceLine),
                ),
              ],
              selected: {_selectedAudience},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _selectedAudience = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),

            // Line selector if audience is line
            if (_selectedAudience == BroadcastAudience.line) ...[
              linesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const SizedBox.shrink(),
                data: (lines) {
                  return DropdownButtonFormField<String>(
                    key: const Key('select_broadcast_line'),
                    initialValue: _selectedLineId,
                    decoration: InputDecoration(
                      labelText: l10n.transportLines,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.alt_route),
                    ),
                    items: lines.map((l) {
                      return DropdownMenuItem(
                        value: l.id,
                        child: Text('${l.code} • ${l.name}'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedLineId = val);
                    },
                    validator: (val) {
                      if (_selectedAudience == BroadcastAudience.line &&
                          (val == null || val.isEmpty)) {
                        return l10n.selectLineHint;
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
            ],

            // 2. Title field
            TextFormField(
              key: const Key('broadcast_title_field'),
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.broadcastTitle,
                hintText: l10n.broadcastTitleHint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.title),
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 14),

            // 3. Body field
            TextFormField(
              key: const Key('broadcast_body_field'),
              controller: _bodyController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.broadcastBody,
                hintText: l10n.broadcastBodyHint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.message_outlined),
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 20),

            // 4. Notification preview card
            Text(
              l10n.previewNotification,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              key: const Key('broadcast_preview_card'),
              elevation: 2,
              color: theme.brightness == Brightness.dark
                  ? Colors.grey.shade900
                  : Colors.grey.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.directions_bus_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Waselni',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '• Maintenant',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _titleController.text.trim().isEmpty
                                ? '📢 ${l10n.broadcastTitle}'
                                : '📢 ${_titleController.text.trim()}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _bodyController.text.trim().isEmpty
                                ? l10n.broadcastBodyHint
                                : _bodyController.text.trim(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 5. Send button
            FilledButton.icon(
              key: const Key('send_broadcast_button'),
              onPressed: _isSending ? null : _handleSend,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isSending ? l10n.loading : l10n.sendBroadcast,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
