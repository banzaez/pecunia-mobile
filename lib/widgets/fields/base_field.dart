import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pecunia/styles/app_border_style.dart';

class BaseField extends StatelessWidget {
  const BaseField({
    super.key,
    this.onChanged,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.selectAllOnFocus,
    this.autofillHints,
    this.focusNode,
    this.enabled = true,
    this.controller,
    this.initialValue,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.minLines,
    this.maxLength,
    this.maxLines = 1,
    this.obscureText = false,
    this.labelText,
    this.hintText,
    this.helperText,
    this.prefixText,
    this.suffixText,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.showLabel = true,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final bool? selectAllOnFocus;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final bool enabled;
  final TextEditingController? controller;
  final String? initialValue;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int? maxLength;
  final int? maxLines;
  final bool obscureText;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? prefixText;
  final String? suffixText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final bool showLabel;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onChanged: onChanged,
      autofocus: autofocus,
      textCapitalization: textCapitalization,
      selectAllOnFocus: selectAllOnFocus,
      autofillHints: autofillHints,
      focusNode: focusNode,
      enabled: enabled,
      controller: controller,
      initialValue: initialValue,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      minLines: minLines,
      maxLength: maxLength,
      maxLines: maxLines,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      scrollPadding: const EdgeInsets.only(bottom: 88),
      decoration: AppBorderStyle.inputDecoration(
        context,
        prefixIcon: prefixIcon,
        prefixText: prefixText,
        suffixText: suffixText,
        suffixIcon: suffixIcon,
        labelText: showLabel ? (labelText ?? hintText) : null,
        hintText: hintText,
        errorText: errorText,
        helperText: helperText,
      ),
    );
  }
}
