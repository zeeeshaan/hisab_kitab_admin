import 'package:flutter/material.dart';
import '../../../constants/app_colors/app_colors.dart';
enum AppTextFieldStyle { filled, outline, transparent }

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.prefix,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.readOnly = false,
    this.enabled = true,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.autofocus = false,
    this.clearable = true,
    this.style = AppTextFieldStyle.filled,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final Widget? prefix;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final bool readOnly;
  final bool enabled;
  final String? errorText;
  final String? helperText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final bool autofocus;
  final bool clearable;
  final AppTextFieldStyle style;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final TextEditingController _c = widget.controller ?? TextEditingController();
  late final FocusNode _f = widget.focusNode ?? FocusNode();
  bool _obscured = false;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  InputBorder _border(BuildContext context) {
    final radius = BorderRadius.circular(12);
    final cs = Theme.of(context).colorScheme;
    switch (widget.style) {
      case AppTextFieldStyle.outline:
        return OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: AppColors.outline));
      case AppTextFieldStyle.transparent:
        return OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: Colors.transparent));
      case AppTextFieldStyle.filled:
      default:
        return OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: AppColors.outline));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextFormField(
      controller: _c,
      focusNode: _f,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: _obscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      style: const TextStyle(color: AppColors.gray800, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: widget.prefix == null ? null : Padding(
          padding: const EdgeInsetsDirectional.only(start: 10, end: 8),
          child: SizedBox(height: 24, width: 24, child: Center(child: widget.prefix)),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.obscureText)
              IconButton(
                tooltip: _obscured ? 'Show' : 'Hide',
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(_obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: AppColors.gray500),
              ),
            if (widget.clearable && (_c.text.isNotEmpty || _f.hasFocus))
              IconButton(
                tooltip: 'Clear',
                onPressed: () { _c.clear(); widget.onChanged?.call(''); setState(() {}); },
                icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.gray400),
              ),
            if (widget.suffix != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: widget.suffix!,
              ),
          ],
        ),
        filled: widget.style == AppTextFieldStyle.filled,
        fillColor: widget.style == AppTextFieldStyle.filled ? Colors.white : Colors.transparent,
        enabledBorder: _border(context),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.focus, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        helperText: widget.helperText,
        errorText: widget.errorText,
        counterText: '',
      ),
    );
  }
}
