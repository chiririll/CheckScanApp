import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/export/receipts_jsonl_share.dart';
import '../../core/state/app_state.dart';
import '../../l10n/app_localizations.dart';
import '../currencies/currencies_page.dart';
import '../merchant/merchants_page.dart';
import '../widgets/navigation.dart';
import 'receipt_import_row.dart';
import 'secret_field.dart';
import 'settings_row.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(l10n.settingsTitle),
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.settingFields.isNotEmpty) ...[
                Text(l10n.providerSecrets, style: AppText.muted(context)),
                const SizedBox(height: 8),
                Text(l10n.providerTokenHint, style: AppText.mutedSmall(context)),
                const SizedBox(height: 12),
                for (final field in state.settingFields)
                  SecretField(state: state, field: field, title: l10n.providerToken(field.label)),
                const SizedBox(height: 16),
              ],
              SettingsRow(
                title: l10n.merchantsTitle,
                trailing: Icon(Icons.chevron_right, size: 18, color: context.palette.muted),
                onTap: () => pushPage<void>(context, MerchantsPage(state: state)),
              ),
              SettingsRow(
                title: l10n.currenciesTitle,
                trailing: Icon(Icons.chevron_right, size: 18, color: context.palette.muted),
                onTap: () => pushPage<void>(context, CurrenciesPage(state: state)),
              ),
              const SizedBox(height: 16),
              Text(l10n.integrations, style: AppText.muted(context)),
              const SizedBox(height: 8),
              SettingsRow(title: l10n.integration1c, trailing: _soon(context, l10n)),
              ExportRow(
                title: l10n.integrationExport,
                icon: Icons.share_outlined,
                state: state,
                export: () => shareReceiptsJsonl(receipts: state.receipts, subject: l10n.exportShareSubject),
              ),
              ReceiptImportRow(state: state),
              SettingsRow(title: l10n.integrationCloud, trailing: _soon(context, l10n)),
            ],
          );
        },
      ),
    );
  }

  Widget _soon(BuildContext context, AppLocalizations l10n) =>
      Text(l10n.soon, style: TextStyle(color: context.palette.muted, fontSize: 12));
}
