import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/extensions.dart';
import '../theme/theme_utils.dart';

class CustomTextFormField extends StatefulWidget {
  final String? hintText;
  final String? label;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextAlign textAlign;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final void Function()? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final Color? fillColor;
  final Color? borderColor;
  final Color? labelColor;
  final bool isRequired;
  final int labelFontSize;
  final bool readOnly;

  const CustomTextFormField({
    super.key,
    this.hintText,
    this.label,
    this.readOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    this.isRequired = false,
    this.fillColor,
    this.borderColor,
    this.controller,
    this.focusNode,
    this.labelColor,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textAlign = TextAlign.start,
    this.textCapitalization = TextCapitalization.sentences,
    this.validator,
    this.labelFontSize = 16,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.inputFormatters,
    this.maxLines = 1,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late bool isObscure;

  @override
  void initState() {
    super.initState();
    isObscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final defaultFillColor = widget.fillColor ?? context.surface;
    final defaultBorderColor = widget.borderColor ?? context.border;
    final defaultLabelColor = widget.labelColor ?? context.textSecondary;

    // Password toggle takes priority; custom suffixIcon is used otherwise
    Widget? effectiveSuffix;
    if (widget.obscureText) {
      effectiveSuffix = IconButton(
        icon: Icon(
          isObscure ? Iconsax.eye_slash : Iconsax.eye,
          color: context.grey500,
          size: 20,
        ),
        onPressed: () => setState(() => isObscure = !isObscure),
      );
    } else {
      effectiveSuffix = widget.suffixIcon;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: widget.label!,
                  style: context.bodySmall.copyWith(
                    color: defaultLabelColor,
                    fontSize: widget.labelFontSize.toDouble(),
                  ),
                ),
                if (widget.isRequired)
                  TextSpan(
                    text: ' *',
                    style: context.bodyMedium.copyWith(
                      color: context.error,
                      fontWeight: FontWeight.bold,
                      fontSize: widget.labelFontSize.toDouble(),
                    ),
                  ),
              ],
            ),
          ),

        if (widget.label != null) heightBox(5),

        TextFormField(
          autofocus: false,
          textCapitalization: widget.textCapitalization,
          textAlign: widget.textAlign,
          readOnly: widget.readOnly,
          focusNode: widget.focusNode,
          style: context.bodySmall.copyWith(color: context.textPrimary),
          controller: widget.controller,
          obscureText: isObscure,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: context.bodySmall.copyWith(color: context.textSecondary),
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, color: context.grey500, size: 20)
                : null,
            suffixIcon: effectiveSuffix,
            fillColor: defaultFillColor,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: defaultBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: defaultBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: context.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: context.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: context.error, width: 2),
            ),
          ),
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          onTap: widget.onTap,
        ),
      ],
    );
  }
}
