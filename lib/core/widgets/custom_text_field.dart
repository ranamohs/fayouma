import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final Color borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final void Function(String)? onFieldSubmitted;
  final Widget? suffixIcon;
  final int? maxLength; // Dynamic max length
  final bool allowOnlyDigits;
  final TextDirection? textDirection;
  final TextAlign? textAlign;
  final Iterable<String>? autofillHints;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? fillColor;
// Dynamic input filter for digits only

  const CustomTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.validator,
    this.onChanged,
    this.borderColor = Colors.grey,
    this.borderRadius = 18.0,
    this.padding,
    this.textInputAction,
    this.focusNode,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.maxLength, // Initialize maxLength
    this.allowOnlyDigits = false,
    this.textDirection,
    this.textAlign,
    this.autofillHints,
    this.readOnly = false,
    this.onTap,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    // Set input formatters dynamically
    List<TextInputFormatter> inputFormatters = [];

    if (maxLength != null) {
      inputFormatters.add(
          LengthLimitingTextInputFormatter(maxLength)); // Add length limiter
    }

    if (allowOnlyDigits) {
      inputFormatters.add(FilteringTextInputFormatter
          .digitsOnly); // Restrict to digits if required
    }

    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        validator: validator,
        autofillHints: autofillHints,
        textInputAction: textInputAction,
        textDirection: textDirection ?? TextDirection.ltr,
        textAlign: textAlign ?? TextAlign.start,
        focusNode: focusNode,
        onFieldSubmitted: onFieldSubmitted,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          fillColor: fillColor ?? Colors.white,
          filled: true,
          hintText: hintText,
          suffixIcon: suffixIcon,
          prefixIcon: prefixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor, width: 2.0),
          ),
        ),
      ),
    );
  }
}
