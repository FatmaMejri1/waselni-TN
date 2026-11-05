import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

/// Categorization of user transport incident reports.
enum ReportType {
  delay,
  crowded,
  breakdown,
  interruption,
  other;

  /// Localized label — requires a [BuildContext] to access [AppLocalizations].
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (this) {
      ReportType.delay => l10n.reportTypeDelay,
      ReportType.crowded => l10n.reportTypeCrowded,
      ReportType.breakdown => l10n.reportTypeBreakdown,
      ReportType.interruption => l10n.reportTypeInterruption,
      ReportType.other => l10n.reportTypeOther,
    };
  }

  /// Fallback French label (used outside widget tree, e.g. Firestore storage key).
  String get labelFr => switch (this) {
        ReportType.delay => 'Retard / Attente',
        ReportType.crowded => 'Forte affluence',
        ReportType.breakdown => 'Panne / Incident',
        ReportType.interruption => 'Interruption',
        ReportType.other => 'Autre',
      };

  IconData get icon => switch (this) {
        ReportType.delay => Icons.timer_outlined,
        ReportType.crowded => Icons.groups_outlined,
        ReportType.breakdown => Icons.warning_amber_rounded,
        ReportType.interruption => Icons.block_rounded,
        ReportType.other => Icons.info_outline,
      };

  Color get color => switch (this) {
        ReportType.delay => Colors.blue.shade700,
        ReportType.crowded => Colors.amber.shade800,
        ReportType.breakdown => Colors.orange.shade800,
        ReportType.interruption => Colors.red.shade700,
        ReportType.other => Colors.blueGrey.shade700,
      };
}
