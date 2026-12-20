// Slovac's unified input field: a label above a pill-shaped field.
// The field's own shape (rounding and borders) comes from inputDecorationTheme
// in the theme, so there is no need to repeat styling on every screen.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pill text field with label above; password fields get a visibility toggle.
/// A pill-shaped text field with a label above it.
/// Password fields (obscure) automatically get a show/hide button.
class SlovacTextField extends StatefulWidget {
  const SlovacTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.icon,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  // obscure=true is for password fields: it hides the typed text and adds the eye button.
  final bool obscure;
  final TextInputType? keyboardType;
  // Validator: returns the error text to show, or null if the input is valid (with Form).
  final String? Function(String?)? validator;
  final IconData? icon;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;

  @override
  State<SlovacTextField> createState() => _SlovacTextFieldState();
}

// The only internal state here: is the password currently hidden or visible?
// That is why the widget is Stateful despite its simplicity.
class _SlovacTextFieldState extends State<SlovacTextField> {
  // Starts hidden if the field is a password field, visible otherwise.
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        // The field itself; its visual styling comes from the global theme, as noted at the top of the file.
        TextFormField(
          controller: widget.controller,
          // Actual text hiding follows the current _hidden state.
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.icon == null ? null : Icon(widget.icon),
            // The eye button appears only in password fields, and tapping it flips _hidden
            // via setState so the icon, tooltip, and text hiding update together in one rebuild.
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _hidden ? 'إظهار الباسورد' : 'إخفاء الباسورد',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: context.subText,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
