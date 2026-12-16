import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/report_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../transport/domain/transport_type.dart';
import '../domain/report_model.dart';
import '../domain/report_type.dart';

enum _TransportTypeFilter { all, bus, metro, train, tgm }

class CreateReportScreen extends ConsumerStatefulWidget {
  const CreateReportScreen({super.key});

  @override
  ConsumerState<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends ConsumerState<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  _TransportTypeFilter _selectedTransportFilter = _TransportTypeFilter.all;
  TransportType _selectedTransportType = TransportType.bus;
  String? _selectedLineId;
  ReportType _selectedReportType = ReportType.delay;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;

    if (_formKey.currentState?.validate() != true) return;

    if (_selectedLineId == null || _selectedLineId!.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pleaseSelectLine)));
      return;
    }

    // Récupérer le profil de l'utilisateur connecté.
    final authUser = ref.read(currentUserProvider).asData?.value;

    if (authUser == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.loginRequired)));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final reportId = DateTime.now().millisecondsSinceEpoch.toString();

      final report = ReportModel(
        id: reportId,
        authorId: authUser.id,
        authorName: authUser.displayName.trim().isNotEmpty
            ? authUser.displayName
            : l10n.defaultAuthorName,
        lineId: _selectedLineId!,
        transportType: _selectedTransportType,
        type: _selectedReportType,
        description: _descriptionController.text.trim(),
        createdAt: DateTime.now(),
      );

      await ref.read(reportServiceProvider).submitReport(report);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.reportShared),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.reportError(e.toString()))));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLinesAsync = ref.watch(activeLinesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportProblemTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 1. Transport Type
            Text(
              l10n.transportType,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<_TransportTypeFilter>(
                segments: [
                  ButtonSegment(
                    value: _TransportTypeFilter.all,
                    label: Text(l10n.all),
                  ),
                  ButtonSegment(
                    value: _TransportTypeFilter.bus,
                    label: Text(l10n.bus),
                    icon: const Icon(Icons.directions_bus),
                  ),
                  ButtonSegment(
                    value: _TransportTypeFilter.metro,
                    label: Text(l10n.metro),
                    icon: const Icon(Icons.subway),
                  ),
                  ButtonSegment(
                    value: _TransportTypeFilter.train,
                    label: Text(l10n.train),
                    icon: const Icon(Icons.train),
                  ),
                  ButtonSegment(
                    value: _TransportTypeFilter.tgm,
                    label: Text(l10n.tgm),
                    icon: const Icon(Icons.tram),
                  ),
                ],
                selected: {_selectedTransportFilter},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedTransportFilter = selection.first;
                    _selectedLineId = null;
                  });
                },
              ),
            ),
            const SizedBox(height: 20),

            // 2. Line selection
            Text(
              l10n.affectedLine,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            activeLinesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text(l10n.linesLoadingError(err.toString())),
              data: (lines) {
                final filteredLines = lines.where((line) {
                  return _selectedTransportFilter == _TransportTypeFilter.all ||
                      line.transportType.name == _selectedTransportFilter.name;
                }).toList();

                if (filteredLines.isEmpty) {
                  return Card(
                    color: Colors.amber.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        l10n.noActiveLinesForType,
                        style: TextStyle(color: Colors.amber.shade900),
                      ),
                    ),
                  );
                }

                return DropdownButtonFormField<String>(
                  initialValue: _selectedLineId,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    hintText: l10n.selectLineHint,
                    prefixIcon: const Icon(Icons.alt_route),
                  ),
                  items: filteredLines.map((line) {
                    return DropdownMenuItem<String>(
                      value: line.id,
                      child: Text(l10n.lineLabel(line.name, line.code)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedLineId = val;

                      final selectedLine = filteredLines.where(
                        (line) => line.id == val,
                      );

                      if (selectedLine.isNotEmpty) {
                        _selectedTransportType =
                            selectedLine.first.transportType;
                      }
                    });
                  },
                  validator: (val) =>
                      val == null ? l10n.pleaseChooseLine : null,
                );
              },
            ),
            const SizedBox(height: 20),

            // 3. Incident Type
            Text(
              l10n.incidentType,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReportType.values.map((type) {
                final isSelected = type == _selectedReportType;

                return FilterChip(
                  avatar: Icon(
                    type.icon,
                    size: 18,
                    color: isSelected ? Colors.white : type.color,
                  ),
                  label: Text(type.label(context)),
                  selected: isSelected,
                  selectedColor: type.color,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedReportType = type);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // 4. Description
            Text(
              l10n.descriptionOptional,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: l10n.descriptionHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 28),

            // 5. Submit Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _isSubmitting ? l10n.submitting : l10n.publishReport,
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
