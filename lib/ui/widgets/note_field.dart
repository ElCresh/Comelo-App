import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final String? error;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  /// A control at the end of the field, such as a button that fills it.
  final Widget? suffix;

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
                  BoxShadow(color: context.palette.urgent, spreadRadius: 1),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.palette.label,
                  borderRadius: radius,
                  border: Border.all(
                    color: hasError
                        ? context.palette.urgent
                        : context.palette.ink.withValues(alpha: 0.45),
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
                      child: Row(
                        children: [
                          Expanded(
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
                                  inputFormatters: inputFormatters,
                                  textInputAction: textInputAction,
                                  autofillHints: autofillHints,
                                  onSubmitted: onSubmitted,
                                  onChanged: onChanged,
                                  style: bodyStyle(),
                                  decoration: InputDecoration.collapsed(
                                    hintText: placeholder,
                                    hintStyle: bodyStyle(
                                      color: context.palette.inkMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Room for the suffix, laid over the field so
                          // that it keeps semantics of its own.
                          if (this.suffix != null) const SizedBox(width: 44),
                        ],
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
    final suffix = this.suffix;
    final withSuffix = suffix == null
        ? field
        : Stack(
            children: [
              field,
              Positioned(
                right: 0,
                bottom: 0,
                width: 44,
                height: _boxHeight(context),
                child: suffix,
              ),
            ],
          );
    if (!hasError) return withSuffix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [withSuffix, const SizedBox(height: 6), NoteError(error)],
    );
  }

  /// The height of the box of a one-line field: the line, scaled as the
  /// text is, and its padding; at least the minimum height.
  static double _boxHeight(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: bodyStyle()),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = painter.height + 22;
    painter.dispose();
    return height < 46 ? 46 : height;
  }
}
