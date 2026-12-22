import 'package:country_flags/country_flags.dart' as flags;
import 'package:material_ui/material_ui.dart';

/// A decorative flag next to a localized language or currency label.
class AppFlag extends StatelessWidget {
  const AppFlag(this.countryCode, {super.key, this.width = 28});

  final String? countryCode;
  final double width;

  @override
  Widget build(BuildContext context) {
    final code = countryCode?.toUpperCase();
    final height = width * 2 / 3;
    final radius = BorderRadius.circular(width * 0.16);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: code == null || code.isEmpty
            ? Icon(Icons.currency_exchange_rounded, size: height)
            : DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: dark ? Colors.white24 : Colors.black12,
                    width: 0.7,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: code == 'RU'
                      ? const _RussianFlag()
                      : flags.CountryFlag.fromCountryCode(
                          code,
                          theme: flags.ImageTheme(width: width, height: height),
                          fallback: Icon(Icons.public_rounded, size: height),
                        ),
                ),
              ),
      ),
    );
  }
}

class _RussianFlag extends StatefulWidget {
  const _RussianFlag();

  @override
  State<_RussianFlag> createState() => _RussianFlagState();
}

class _RussianFlagState extends State<_RussianFlag>
    with WidgetsBindingObserver {
  // The app's own locale can be set independently of the device language.
  bool get _isRussian =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ru';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final russian = _isRussian;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(child: ColoredBox(color: Colors.white)),
        Expanded(
          child: ColoredBox(
            color: russian ? const Color(0xff0039a6) : const Color(0xff0083d6),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: russian ? const Color(0xffd52b1e) : Colors.white,
          ),
        ),
      ],
    );
  }
}
