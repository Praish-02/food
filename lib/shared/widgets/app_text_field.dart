import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Styled text input field used throughout the app.
/// Supports prefix icon, suffix, phone prefix, and validation.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.prefixWidget,
    this.suffixIcon,
    this.suffixWidget,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLength,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.inputFormatters,
    this.focusNode,
    this.fillColor,
    this.borderRadius,
    this.contentPadding,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? prefixWidget;
  final IconData? suffixIcon;
  final Widget? suffixWidget;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final bool autofocus;
  final int? maxLength;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final Color? fillColor;
  final double? borderRadius;
  final EdgeInsets? contentPadding;

  /// Factory: phone number input with +91 prefix.
  factory AppTextField.phone({
    Key? key,
    TextEditingController? controller,
    String? label,
    String? errorText,
    FormFieldValidator<String>? validator,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    bool autofocus = false,
  }) {
    return AppTextField(
      key: key,
      controller: controller,
      label: label,
      hint: 'Phone number',
      errorText: errorText,
      validator: validator,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      maxLength: 10,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      inputFormatters: [_PhoneNumberFormatter()],
      prefixWidget: Container(
        padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.sm),
        child: Text(
          '+91',
          style: AppTextStyles.titleMedium(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTextStyles.labelLarge(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: enabled,
          autofocus: autofocus,
          maxLength: maxLength,
          maxLines: maxLines,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          onTap: onTap,
          validator: validator,
          inputFormatters: inputFormatters,
          style: AppTextStyles.bodyLarge(),
          decoration: InputDecoration(
            hintText: hint,
            counterText: '', // hide maxLength counter
            fillColor: fillColor,
            contentPadding: contentPadding,
            prefixIcon: prefixWidget ??
                (prefixIcon != null
                    ? Icon(prefixIcon, size: 20, color: AppColors.mediumGrey)
                    : null),
            prefixIconConstraints: prefixWidget != null
                ? const BoxConstraints(minWidth: 0, minHeight: 0)
                : null,
            suffixIcon: suffixWidget ??
                (suffixIcon != null
                    ? Icon(suffixIcon, size: 20, color: AppColors.mediumGrey)
                    : null),
            errorText: errorText,
            border: borderRadius != null
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius!),
                    borderSide: BorderSide.none,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Keeps only the digits. A pasted or autofilled number often starts with +91
/// or 0. That part goes too, because otherwise the last digits of the number
/// would be cut off.
class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final value = FilteringTextInputFormatter.digitsOnly
        .formatEditUpdate(oldValue, newValue);
    final digits = value.text;
    final String number;
    if (digits.length == 12 && digits.startsWith('91')) {
      number = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      number = digits.substring(1);
    } else {
      return value;
    }
    return TextEditingValue(
      text: number,
      selection: TextSelection.collapsed(offset: number.length),
    );
  }
}
