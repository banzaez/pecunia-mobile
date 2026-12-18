part of '../loan_form_screen.dart';

class _HeroPrincipalCard extends StatelessWidget {
  const _HeroPrincipalCard({
    super.key,
    required this.label,
    required this.controller,
    required this.currency,
    required this.onPickCurrency,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final Currency currency;
  final VoidCallback onPickCurrency;
  final VoidCallback onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final errorColor = AppColors.errorOnSurface(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          borderColor: hasError ? errorColor : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyle.labelMd(color: onSurfaceVariant),
                    ),
                  ),
                  Material(
                    color: AppColors.surfaceContainerLow(context),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: AppColors.outlineVariant(context),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onPickCurrency,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (currency.flag.isNotEmpty) ...[
                              Text(
                                currency.flag,
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              currency.code,
                              style: AppTextStyle.labelMd(color: onSurface),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => onChanged(),
                      style: AppTextStyle.displayLgMobile(color: onSurface),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: AppTextStyle.displayLgMobile(
                          color: onSurfaceVariant.withValues(alpha: 0.35),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (currency.symbol.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      currency.symbol,
                      style: AppTextStyle.headlineMd(
                        color: AppColors.neutralSecondary(context),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 6),
              child: Text(
                errorText!,
                style: AppTextStyle.bodySm(color: errorColor),
              ),
            ),
          ),
      ],
    );
  }
}
