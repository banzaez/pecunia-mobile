import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/data/currency_rates/currency_rate_source.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/exchange_rate_format.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/fields/currency_picker_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

class CurrencyRatesScreen extends ConsumerStatefulWidget {
  const CurrencyRatesScreen({super.key});

  @override
  ConsumerState<CurrencyRatesScreen> createState() =>
      _CurrencyRatesScreenState();
}

class _CurrencyRatesScreenState extends ConsumerState<CurrencyRatesScreen> {
  static const _commonCodes = [
    'USD',
    'EUR',
    'GBP',
    'UAH',
    'RUB',
    'PLN',
    'CHF',
    'JPY',
    'CNY',
    'TRY',
    'KZT',
    'GEL',
    'AED',
    'CAD',
    'AUD',
    'INR',
    'KRW',
    'BRL',
  ];

  static final Uri _exchangeRateAttributionUri = Uri.parse(
    'https://www.exchangerate-api.com',
  );

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(currencyRateSyncProvider.notifier).syncIfNeeded();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final baseCurrency = ref.watch(
      settingsNotifierProvider.select((s) => s.currency),
    );
    final baseCode = baseCurrency?.code ?? 'USD';
    final wallets = ref.watch(walletNotifierProvider).wallets;
    final rates = ref.watch(currencyRateNotifierProvider);
    final rateNotifier = ref.read(currencyRateNotifierProvider.notifier);
    final syncState = ref.watch(currencyRateSyncProvider);
    final syncNotifier = ref.read(currencyRateSyncProvider.notifier);
    const currencyService = CurrencyService();

    final walletCodes = <String>{
      for (final w in wallets)
        if (w.currency != null && w.currency!.code != baseCode)
          w.currency!.code,
    };

    final customCodes = <String>{
      for (final key in rates.keys)
        if (key.endsWith('_$baseCode') && key.length > baseCode.length + 1)
          key.substring(0, key.length - baseCode.length - 1)
        else if (key.startsWith('${baseCode}_') &&
            key.length > baseCode.length + 1)
          key.substring(baseCode.length + 1)
        else if (!key.contains('_') && key != baseCode)
          key,
    };

    final activeCodes = {...walletCodes, ...customCodes}.toList()..sort();
    final otherCodes = _commonCodes
        .where((c) => c != baseCode && !activeCodes.contains(c))
        .toList();

    final hasCustom = rates.isNotEmpty;
    final selectedSource = syncState.meta.selectedSource;
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final primary = AppColors.primary(context);

    final listView = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineVariant),
          ),
          child: Row(
            children: [
              Text(
                baseCurrency?.flag ?? '💱',
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.currencyRatesBaseInfo(baseCode),
                      style: AppTextStyle.titleMd(color: onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.currencyRatesSubtitle,
                      style: AppTextStyle.bodySm(color: onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.currencyRatesSourceSection,
          style: AppTextStyle.labelLg(color: onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        _RateSourceCard(
          syncState: syncState,
          onSelectSource: (source) => syncNotifier.selectSource(source),
          onSyncNow: () => syncNotifier.syncIfNeeded(force: true),
          onOpenAttribution: () => _openAttribution(context),
        ),
        if (activeCodes.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.currencyRatesActiveSection,
            style: AppTextStyle.labelLg(color: onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          _ratesCard(
            context,
            codes: activeCodes,
            baseCode: baseCode,
            currencyService: currencyService,
            rateNotifier: rateNotifier,
            onTapCode: (code) =>
                _editRate(context, ref, code: code, baseCode: baseCode),
          ),
        ],
        if (otherCodes.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.currencyRatesOtherSection,
            style: AppTextStyle.labelLg(color: onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          _ratesCard(
            context,
            codes: otherCodes,
            baseCode: baseCode,
            currencyService: currencyService,
            rateNotifier: rateNotifier,
            onTapCode: (code) =>
                _editRate(context, ref, code: code, baseCode: baseCode),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showModalBottomSheet<Currency>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              backgroundColor: AppColors.sheetBackground(context),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              builder: (_) => CurrencyPickerSheet(
                selectedCode: null,
                favoriteCode: baseCode,
              ),
            );
            if (picked != null && picked.code != baseCode && context.mounted) {
              await _editRate(
                context,
                ref,
                code: picked.code,
                baseCode: baseCode,
              );
            }
          },
          icon: Icon(Icons.add_rounded, color: primary),
          label: Text(l10n.currencyRatesAdd),
        ),
      ],
    );

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.currencyRatesTitle,
        actions: [
          if (selectedSource.isOnline)
            IconButton(
              tooltip: l10n.currencyRatesUpdateNow,
              onPressed: syncState.isSyncing
                  ? null
                  : () => syncNotifier.syncIfNeeded(force: true),
              icon: syncState.isSyncing
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primary,
                      ),
                    )
                  : const Icon(Icons.sync_rounded),
            ),
          if (hasCustom)
            IconButton(
              tooltip: l10n.currencyRatesResetAll,
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: l10n.currencyRatesResetAll,
                  content: l10n.currencyRatesResetConfirm,
                  confirmLabel: l10n.currencyRatesResetAll,
                  cancelLabel: l10n.dialogDeleteCancel,
                );
                if (confirmed == true) {
                  await rateNotifier.resetAllRates();
                }
              },
              icon: const Icon(Icons.restart_alt_rounded),
            ),
        ],
      ),
      body: selectedSource.isOnline
          ? RefreshIndicator(
              onRefresh: () => syncNotifier.syncIfNeeded(force: true),
              child: listView,
            )
          : listView,
    );
  }

  Future<void> _openAttribution(BuildContext context) async {
    try {
      final launched = await launchUrl(
        _exchangeRateAttributionUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).error)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).error)),
        );
      }
    }
  }

  Widget _ratesCard(
    BuildContext context, {
    required List<String> codes,
    required String baseCode,
    required CurrencyService currencyService,
    required CurrencyRateNotifier rateNotifier,
    required ValueChanged<String> onTapCode,
  }) {
    final l10n = AppLocalizations.of(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < codes.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: outlineVariant,
              ),
            Builder(
              builder: (context) {
                final code = codes[i];
                final currency = currencyService.findByCode(code);
                final rate = rateNotifier.rateToBase(code, baseCode);
                final isCustom = rateNotifier.hasCustomRate(code, baseCode);
                final isApi = rateNotifier.hasApiRate(code, baseCode);
                final hasKnown = rateNotifier.hasKnownRate(code, baseCode);
                final rateText = formatExchangeRate(rate);

                return InkWell(
                  onTap: () => onTapCode(code),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Text(
                          currency?.flag ?? '💱',
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    code,
                                    style: AppTextStyle.titleMd(
                                      color: onSurface,
                                    ),
                                  ),
                                  if (isCustom) ...[
                                    const SizedBox(width: 6),
                                    _RateBadge(
                                      label: l10n.currencyRatesCustomBadge,
                                      backgroundColor:
                                          AppColors.incomeContainerColor(
                                            context,
                                          ),
                                      textColor:
                                          AppColors.onIncomeContainerColor(
                                            context,
                                          ),
                                    ),
                                  ] else if (isApi) ...[
                                    const SizedBox(width: 6),
                                    _RateBadge(
                                      label: l10n.currencyRatesApiBadge,
                                      backgroundColor:
                                          AppColors.surfaceContainerHigh(
                                            context,
                                          ),
                                      textColor: onSurfaceVariant,
                                    ),
                                  ] else if (!hasKnown) ...[
                                    const SizedBox(width: 6),
                                    _RateBadge(
                                      label: l10n.currencyRatesNoRateBadge,
                                      backgroundColor:
                                          AppColors.expenseContainerColor(
                                            context,
                                          ),
                                      textColor:
                                          AppColors.onExpenseContainerColor(
                                            context,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                              if (currency != null)
                                Text(
                                  currency.name,
                                  style: AppTextStyle.bodySm(
                                    color: onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '1 $code = $rateText $baseCode',
                          style: AppTextStyle.monoSm(
                            color: isCustom ? primary : onSurface,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _editRate(
    BuildContext context,
    WidgetRef ref, {
    required String code,
    required String baseCode,
  }) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(currencyRateNotifierProvider.notifier);
    final currentRate = notifier.rateToBase(code, baseCode);
    final marketRate = notifier.defaultRateToBase(code, baseCode);
    final hasCustom = notifier.hasCustomRate(code, baseCode);
    final String? hintText;
    if (notifier.hasApiDefaultRate(code, baseCode)) {
      hintText = l10n.currencyRatesMarketHint(
        code,
        formatExchangeRate(marketRate),
        baseCode,
      );
    } else if (notifier.hasKnownDefaultRate(code, baseCode)) {
      hintText = l10n.currencyRatesDefaultHint(
        code,
        formatExchangeRate(marketRate),
        baseCode,
      );
    } else {
      hintText = null;
    }

    final result = await showDialog<String?>(
      context: context,
      builder: (_) => _EditRateDialog(
        code: code,
        baseCode: baseCode,
        initialText: formatExchangeRateInput(currentRate),
        hintText: hintText,
        hasCustom: hasCustom,
      ),
    );

    if (result == null) return;
    if (result == '__reset__') {
      await notifier.removeDirectRate(code, baseCode);
      return;
    }
    final parsed = double.tryParse(result.replaceAll(',', '.'));
    if (parsed != null && parsed.isFinite && parsed > 0) {
      await notifier.setDirectRate(code, baseCode, parsed);
    }
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Text(
        label,
        style: AppTextStyle.bodySm(color: textColor),
      ),
    );
  }
}

class _RateSourceCard extends StatelessWidget {
  const _RateSourceCard({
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

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineVariant),
      ),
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
                top: i == 0 ? const Radius.circular(16) : Radius.zero,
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
                bottom: Radius.circular(16),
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

    final fallbackSource = syncState.usedFallback ? meta.lastFetchedSource : null;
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

class _EditRateDialog extends StatefulWidget {
  const _EditRateDialog({
    required this.code,
    required this.baseCode,
    required this.initialText,
    required this.hintText,
    required this.hasCustom,
  });

  final String code;
  final String baseCode;
  final String initialText;
  final String? hintText;
  final bool hasCustom;

  @override
  State<_EditRateDialog> createState() => _EditRateDialogState();
}

class _EditRateDialogState extends State<_EditRateDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final trimmed = _controller.text.trim();
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      setState(() => _errorText = l10n.currencyRatesInvalidError);
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.currencyRatesEditTitle(widget.code, widget.baseCode)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            onSubmitted: (_) => _submit(l10n),
            decoration: InputDecoration(
              prefixText: '1 ${widget.code} = ',
              suffixText: ' ${widget.baseCode}',
              errorText: _errorText,
              border: const OutlineInputBorder(),
            ),
          ),
          if (widget.hintText != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.hintText!,
              style: AppTextStyle.bodySm(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (widget.hasCustom)
          TextButton(
            onPressed: () => Navigator.of(context).pop('__reset__'),
            child: Text(l10n.currencyRatesUseDefault),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: () => _submit(l10n),
          child: Text(l10n.settingTranSave),
        ),
      ],
    );
  }
}
