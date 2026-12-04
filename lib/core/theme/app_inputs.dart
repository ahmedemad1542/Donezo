import 'package:flutter/material.dart';

InputDecoration appInputDecoration(
  BuildContext context, {
  required String label,
  String? hint,
}) {
  final colorScheme = Theme.of(context).colorScheme;

  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    labelText: label,
    hintText: hint,
    counterText: '',
    filled: true,
    fillColor: colorScheme.surfaceContainerLow,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(colorScheme.outlineVariant),
    enabledBorder: border(colorScheme.outlineVariant),
    focusedBorder: border(colorScheme.primary, 2),
    errorBorder: border(colorScheme.error),
    focusedErrorBorder: border(colorScheme.error, 2),
  );
}
