import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/comelo_theme.dart';
import 'item_sheet.dart';
import 'paper_sheet.dart';

/// How many packages of a row an action takes: − value +, "of max". The
/// value goes from 1 to [max]; with no [max] it has no upper bound and no
/// "of max".
class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
    this.label,
    this.keyPrefix = 'count',
    this.showMax = true,
  });

  final int value;
  final int? max;
  final ValueChanged<int> onChanged;

  /// The label before the controls; "Packs" when null.
  final String? label;

  /// Prefix of the control keys (`-less`, `-more`, `-value`), so that two
  /// steppers can share a sheet.
  final String keyPrefix;

  /// Whether "of max" is written after the controls; the value stops at
  /// [max] either way.
  final bool showMax;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final large = largeText(context);
    final title = label ?? l10n.packages;
    final controls = <Widget>[
      SizedBox(
        width: 52,
        child: ComeloRaisedButton(
          key: ValueKey('$keyPrefix-less'),
          label: '−',
          semanticLabel: l10n.countLessOf(title),
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
        ),
      ),
      _CarvedValue(value: value, valueKey: ValueKey('$keyPrefix-value')),
      SizedBox(
        width: 52,
        child: ComeloRaisedButton(
          key: ValueKey('$keyPrefix-more'),
          label: '+',
          semanticLabel: l10n.countMoreOf(title),
          onPressed: max == null || value < max!
              ? () => onChanged(value + 1)
              : null,
        ),
      ),
      if (max case final max? when showMax)
        Text(
          l10n.countOfMax(max),
          style: bodyStyle(color: context.palette.inkMuted),
        ),
    ];
    if (large) {
      // Large text: the label above, the controls wrapping if need be.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetLabel(title),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: controls,
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: SheetLabel(title)),
        controls[0],
        const SizedBox(width: 8),
        controls[1],
        const SizedBox(width: 8),
        controls[2],
        if (controls.length > 3) ...[const SizedBox(width: 10), controls[3]],
      ],
    );
  }
}

/// The value of the stepper, carved into the paper.
class _CarvedValue extends StatelessWidget {
  const _CarvedValue({required this.value, required this.valueKey});

  final int value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    const inset = ComeloShadows.field;
    final radius = BorderRadius.circular(ComeloRadii.field);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 64),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: ComeloColors.padButtonHighlight,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.palette.label,
              borderRadius: radius,
              border: Border.all(
                color: context.palette.ink.withValues(alpha: 0.45),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: inset.y + inset.blur * 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [inset.color, inset.color.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 64,
                    minHeight: 46,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        '$value',
                        key: valueKey,
                        style: bodyStyle(size: 19, weight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
