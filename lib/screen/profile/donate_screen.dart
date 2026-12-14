import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_constants.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';

class DonateScreen extends StatelessWidget {
  const DonateScreen({super.key});

  static const usdtAddress = 'TNiAXq6Jj8uRcgZmkQUCpDQvdmmSZzoGTi';
  static const ethAddress = '0x6df5fc17f75075c0c65d418678af584c797cba98';
  static const btcAddress = '15U6vrF2TM1xzC1N9JSda5FeRFBXZBh3op';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final outlineVariant = AppColors.outlineVariant(context);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.donateTitle),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Thank You Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: outlineVariant),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.expenseContainerColor(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite_rounded,
                        color: AppColors.expenseAccent(context),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.donateThanks,
                      style: AppTextStyle.headlineMd(color: onSurface),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.donateDescription,
                      style: AppTextStyle.bodyMd(color: onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Material(
                      color: AppColors.surfaceContainerLow(context),
                      shape: StadiumBorder(
                        side: BorderSide(color: outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _launchMail(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.mail_outline_rounded,
                                size: 18,
                                color: primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.donateContactAuthor,
                                style: AppTextStyle.labelMd(color: onSurface),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Crypto Wallets
              Semantics(
                header: true,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    l10n.donateCrypto,
                    style: AppTextStyle.labelMd(color: onSurfaceVariant),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _CryptoCard(
                name: 'Bitcoin (BTC)',
                address: btcAddress,
                onCopy: () => _copyToClipboard(context, btcAddress),
              ),
              const SizedBox(height: 12),
              _CryptoCard(
                name: 'Ethereum (ETH · ERC-20)',
                address: ethAddress,
                onCopy: () => _copyToClipboard(context, ethAddress),
              ),
              const SizedBox(height: 12),
              _CryptoCard(
                name: 'USDT (TRC-20)',
                address: usdtAddress,
                onCopy: () => _copyToClipboard(context, usdtAddress),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchMail(BuildContext context) async {
    final Uri url = Uri.parse('mailto:${AppConstants.supportEmail}');
    if (!await launchUrl(url) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).error)),
      );
    }
  }

  void _copyToClipboard(BuildContext context, String address) {
    final l10n = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: address));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.donateCopied),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _CryptoCard extends StatelessWidget {
  const _CryptoCard({
    required this.name,
    required this.address,
    required this.onCopy,
  });

  final String name;
  final String address;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final outlineVariant = AppColors.outlineVariant(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: AppTextStyle.titleMd(color: onSurface),
                ),
              ),
              Material(
                color: AppColors.surfaceContainerLow(context),
                shape: StadiumBorder(
                  side: BorderSide(color: outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onCopy,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.content_copy_rounded,
                          size: 14,
                          color: primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          MaterialLocalizations.of(context).copyButtonLabel,
                          style: AppTextStyle.labelSm(color: primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            address,
            style: AppTextStyle.monoSm(color: onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
