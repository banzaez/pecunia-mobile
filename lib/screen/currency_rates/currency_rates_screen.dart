import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/currency_rate_sync_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/currency_rates/widgets/edit_rate_dialog.dart';
import 'package:pecunia/screen/currency_rates/widgets/rate_badge.dart';
import 'package:pecunia/screen/currency_rates/widgets/rate_source_card.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/exchange_rate_format.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/fields/currency_picker_sheet.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pecunia/util/app_snackbars.dart';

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
            borderRadius: AppRadius.lgAll,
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
        RateSourceCard(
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
                  if (!context.mounted) return;
                  final notice = prepareUndoNotice(
                    context,
                    '${l10n.undoDeleted} · ${l10n.currencyRatesTitle}',
                  );
                  await rateNotifier.resetAllRates();
                  notice(() => rateNotifier.restoreRates(rates));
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
        showAppErrorSnackBar(context, AppLocalizations.of(context).error);
      }
    } catch (_) {
      if (context.mounted) {
        showAppErrorSnackBar(context, AppLocalizations.of(context).error);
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
        borderRadius: AppRadius.lgAll,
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
                  borderRadius: AppRadius.lgAll,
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
                                    RateBadge(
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
                                    RateBadge(
                                      label: l10n.currencyRatesApiBadge,
                                      backgroundColor:
                                          AppColors.surfaceContainerHigh(
                                            context,
                                          ),
                                      textColor: onSurfaceVariant,
                                    ),
                                  ] else if (!hasKnown) ...[
                                    const SizedBox(width: 6),
                                    RateBadge(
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

    final result = await showDialog<EditRateResult?>(
      context: context,
      builder: (_) => EditRateDialog(
        code: code,
        baseCode: baseCode,
        initialText: formatExchangeRateInput(currentRate),
        hintText: hintText,
        hasCustom: hasCustom,
      ),
    );

    switch (result) {
      case null:
        return;
      case EditRateReset():
        if (!context.mounted) return;
        final keys = {code, '${code}_$baseCode', '${baseCode}_$code'};
        final previous = Map.of(ref.read(currencyRateNotifierProvider))
          ..removeWhere((k, _) => !keys.contains(k));
        final notice = prepareUndoNotice(
          context,
          '${l10n.undoDeleted} · $code / $baseCode',
        );
        await notifier.removeDirectRate(code, baseCode);
        if (previous.isNotEmpty) notice(() => notifier.restoreRates(previous));
      case EditRateValue(:final rate):
        await notifier.setDirectRate(code, baseCode, rate);
    }
  }
}
