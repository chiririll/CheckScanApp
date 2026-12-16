import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/export/receipts_jsonl_import.dart';
import '../../core/state/app_state.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/navigation.dart';
import 'settings_row.dart';

class ReceiptImportRow extends StatefulWidget {
  const ReceiptImportRow({super.key, required this.state});

  final AppState state;

  @override
  State<ReceiptImportRow> createState() => _ReceiptImportRowState();
}

class _ReceiptImportRowState extends State<ReceiptImportRow> {
  bool _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      // Android file providers do not consistently assign a MIME type to JSONL.
      final file = await openFile();
      if (file == null || !mounted) return;
      final contents = await file.readAsString();
      if (!mounted) return;
      final result = await widget.state.importReceiptsJsonl(contents);
      if (!mounted) return;
      showSnack(
        context,
        result.added + result.skipped == 0
            ? l10n.receiptImportEmpty
            : l10n.receiptImportResult(result.added, result.skipped),
      );
    } on InvalidReceiptJsonl catch (error) {
      if (mounted) showSnack(context, l10n.receiptImportInvalidLine(error.line));
    } catch (_) {
      if (mounted) showSnack(context, l10n.receiptImportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsRow(
      title: AppLocalizations.of(context).receiptImportTitle,
      onTap: _busy ? null : _run,
      trailing: _busy
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(Icons.file_open_outlined, size: 18, color: context.palette.muted),
    );
  }
}
