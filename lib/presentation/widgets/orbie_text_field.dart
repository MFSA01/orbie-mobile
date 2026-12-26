import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../illustration/orbie_icons.dart';
import 'context_ext.dart';

/// Pesan salah dengan ikon, supaya tidak hanya mengandalkan warna.
class InlineError extends StatelessWidget {
  const InlineError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: OrbieIcon(
            OrbieIcons.alert,
            size: 18,
            color: OrbieColors.errorText,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            style: context.text.bodyMedium!.copyWith(
              color: OrbieColors.errorText,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Input 52 dengan label di atas.
class OrbieTextField extends StatelessWidget {
  const OrbieTextField({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.hint,
    this.error,
    this.helper,
    this.suffix,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.done,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? error;
  final Widget? helper;
  final Widget? suffix;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    final hasError = error != null;
    final style = context.text.bodyLarge!.copyWith(
      fontSize: 16,
      height: 24 / 16,
      color: OrbieColors.ink,
    );
    final line = hasError ? OrbieColors.errorText : OrbieColors.inputLine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(label, style: context.text.labelMedium)),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscure,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            autocorrect: false,
            style: style,
            onChanged: onChanged,
            onSubmitted: (_) => onSubmitted?.call(),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.copyWith(color: OrbieColors.placeholder),
              filled: true,
              fillColor: hasError ? OrbieColors.inputError : OrbieColors.paper,
              hoverColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 14,
              ),
              constraints: const BoxConstraints(minHeight: 52),
              enabledBorder: border(line),
              focusedBorder: border(OrbieColors.blue, 2),
              suffixIcon: suffix == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: suffix,
                    ),
              suffixIconConstraints: const BoxConstraints(),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          InlineError(error!),
        ] else if (helper != null) ...[
          const SizedBox(height: 6),
          helper!,
        ],
      ],
    );
  }
}
