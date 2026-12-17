import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/app_card.dart';

class RateSourceCard extends StatelessWidget {
  const RateSourceCard({
    super.key,
    required this.syncState,
    required this.onSelectSource,
    required this.onSyncNow,
    required this.onOpenAttribution,
  });

  final CurrencyRateSyncState syncState;
  final ValueChanged<CurrencyRateSource> onSelectSource;
  final VoidCallback onSyncNow;
  final VoidCallback onOpenAttribution;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final meta = syncState.meta;

    final options = [
      (
        source: CurrencyRateSource.fawazAhmed,
        title: l10n.currencyRatesSourceFawaz,
        subtitle: l10n.currencyRatesSourceFawazDesc,
        icon: Icons.cloud_done_outlined,
      ),
      (
        source: CurrencyRateSource.exchangeRateApi,
        title: l10n.currencyRatesSourceExchangeRate,
        subtitle: l10n.currencyRatesSourceExchangeRateDesc,
        icon: Icons.public_rounded,
      ),
      (
        source: CurrencyRateSource.manual,
        title: l10n.currencyRatesSourceManual,
        subtitle: l10n.currencyRatesSourceManualDesc,
        icon: Icons.tune_rounded,
      ),
    ];

    final showAttribution =
        meta.selectedSource == CurrencyRateSource.exchangeRateApi ||
        meta.lastFetchedSource == CurrencyRateSource.exchangeRateApi;

    return AppCard(
      borderColor: outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: outlineVariant,
              ),
            InkWell(
              onTap: () => onSelectSource(options[i].source),
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? const Radius.circular(AppRadius.lg) : Radius.zero,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      options[i].icon,
                      size: 20,
                      color: meta.selectedSource == options[i].source
                          ? primary
                          : onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            options[i].title,
                            style: AppTextStyle.titleMd(color: onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            options[i].subtitle,
                            style: AppTextStyle.bodySm(color: onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      meta.selectedSource == options[i].source
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: meta.selectedSource == options[i].source
                          ? primary
                          : onSurfaceVariant,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
          Divider(height: 1, color: outlineVariant),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: _buildStatusFooter(context, l10n),
          ),
          if (showAttribution) ...[
            Divider(height: 1, color: outlineVariant),
            InkWell(
              onTap: onOpenAttribution,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.open_in_new_rounded,
                      size: 14,
                      color: onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.currencyRatesAttribution,
                      style: AppTextStyle.bodySm(color: primary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusFooter(BuildContext context, AppLocalizations l10n) {
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final meta = syncState.meta;

    if (syncState.isSyncing) {
      return Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: primary),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.currencyRatesUpdating,
            style: AppTextStyle.bodySm(color: onSurfaceVariant),
          ),
        ],
      );
    }

    if (syncState.errorMessage != null) {
      return Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: AppColors.errorOnSurface(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              syncState.hasCachedRates
                  ? l10n.currencyRatesUpdateError
                  : l10n.currencyRatesUpdateErrorNoCache,
              style: AppTextStyle.bodySm(
                color: AppColors.errorOnSurface(context),
              ),
            ),
          ),
          TextButton(
            onPressed: onSyncNow,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(l10n.currencyRatesRetry),
          ),
        ],
      );
    }

    if (!meta.selectedSource.isOnline) {
      return Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 15, color: onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.currencyRatesOfflineHint,
              style: AppTextStyle.bodySm(color: onSurfaceVariant),
            ),
          ),
        ],
      );
    }

    final fetchedAt = meta.lastFetchedAt;
    final ratesDateSuffix =
        (meta.ratesDate != null && meta.ratesDate!.isNotEmpty)
        ? ' · ${meta.ratesDate}'
        : '';
    final statusText = fetchedAt != null
        ? '${l10n.currencyRatesUpdatedAt(DateFormat.yMMMd().add_Hm().format(fetchedAt.toLocal()))}$ratesDateSuffix'
        : l10n.currencyRatesNeverUpdated;

    final fallbackSource = syncState.usedFallback
        ? meta.lastFetchedSource
        : null;
    final fallbackLabel = switch (fallbackSource) {
      CurrencyRateSource.fawazAhmed => l10n.currencyRatesSourceFawaz,
      CurrencyRateSource.exchangeRateApi =>
        l10n.currencyRatesSourceExchangeRate,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.schedule_rounded, size: 15, color: onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                statusText,
                style: AppTextStyle.bodySm(color: onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: onSyncNow,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(l10n.currencyRatesUpdateNow),
            ),
          ],
        ),
        if (fallbackLabel != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.currencyRatesFallbackNotice(fallbackLabel),
            style: AppTextStyle.bodySm(color: primary),
          ),
        ],
      ],
    );
  }
}
