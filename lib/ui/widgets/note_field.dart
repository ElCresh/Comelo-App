import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../theme/comelo_theme.dart';
import 'pinned_note.dart';

/// A text field carved into the paper: label above, inset shadow from the
/// top, the error (if any) underneath.
class NoteField extends StatelessWidget {
  const NoteField({
    super.key,
    required this.label,
    required this.controller,
    this.placeholder,
    this.error,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final String? error;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    const inset = ComeloShadows.field;
    final radius = BorderRadius.circular(ComeloRadii.field);
    final error = this.error;
    final hasError = error != null;
    // The label and the field are announced together.
    final field = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: bodyStyle(size: 14, weight: FontWeight.w600)),
          const SizedBox(height: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                const BoxShadow(
                  color: ComeloColors.padButtonHighlight,
                  offset: Offset(0, 1),
                ),
                if (hasError)
                  const BoxShadow(color: ComeloColors.urgent, spreadRadius: 1),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ComeloColors.label,
                  borderRadius: radius,
                  border: Border.all(
                    color: hasError
                        ? ComeloColors.urgent
                        : ComeloColors.ink.withValues(alpha: 0.45),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: inset.y + inset.blur * 2,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                inset.color,
                                inset.color.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 46),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: 1,
                          heightFactor: 1,
                          child: TextField(
                            controller: controller,
                            obscureText: obscureText,
                            autocorrect: false,
                            enableSuggestions: !obscureText,
                            keyboardType: keyboardType,
                            textInputAction: textInputAction,
                            autofillHints: autofillHints,
                            onSubmitted: onSubmitted,
                            style: bodyStyle(),
                            decoration: InputDecoration.collapsed(
                              hintText: placeholder,
                              hintStyle: bodyStyle(
                                color: ComeloColors.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!hasError) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [field, const SizedBox(height: 6), NoteError(error)],
    );
  }
}
