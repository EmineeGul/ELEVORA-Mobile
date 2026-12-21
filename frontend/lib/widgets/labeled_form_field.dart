import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';

class LabeledFormField extends StatelessWidget {
  const LabeledFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.validator,
    required this.autofillHints,
    required this.keyboardType,
    required this.textInputAction,
    required this.enabled,
    this.obscureText = false,
    this.trailing,
    this.onSubmitted,
    this.contextMenuBuilder = _defaultMenu,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Iterable<String>? autofillHints;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool enabled;
  final bool obscureText;
  final Widget? trailing;
  final ValueChanged<String>? onSubmitted;
  final EditableTextContextMenuBuilder contextMenuBuilder;

  static Widget _defaultMenu(BuildContext context, EditableTextState state) =>
      AdaptiveTextSelectionToolbar.editableText(editableTextState: state);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: text.labelMedium!.copyWith(color: AppColors.navy),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            contextMenuBuilder: contextMenuBuilder,
            enabled: enabled,
            validator: validator,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            obscureText: obscureText,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.none,
            style: text.bodyLarge,
            onFieldSubmitted: onSubmitted,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, size: 20),
              suffixIcon: trailing,
            ),
          ),
        ),
      ],
    );
  }
}
