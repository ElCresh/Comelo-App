import 'package:entro_design/entro_design.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/pantry_item.dart';
import '../../l10n/app_localizations.dart';
import '../theme/entro_theme.dart';
import 'textured_surface.dart';

/// Opens the product sheet: a sheet of paper brought to the front with the
/// product and its actions. In the prototype every action just closes it.
Future<void> showItemSheet(BuildContext context, PantryItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C1E1108),
    elevation: 0,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 200),
      reverseDuration: Duration(milliseconds: 150),
    ),
    builder: (context) => _ItemSheet(item: item),
  );
}

class _ItemSheet extends StatelessWidget {
  const _ItemSheet({required this.item});

  final PantryItem item;

  String _expiryText(BuildContext context, AppLocalizations l10n) {
    final expiry = item.expiry;
    if (expiry == null) return l10n.noDate;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final format = expiry.monthOnly
        ? DateFormat.yMMMM(locale)
        : DateFormat.yMMMMd(locale);
    return format.format(expiry.effectiveDate);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(EntroRadii.sheet);
    void close() => Navigator.of(context).pop();
    final details = [_expiryText(context, l10n), ?item.quantity].join('  ·  ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              offset: Offset(0, 6),
              blurRadius: 18,
            ),
          ],
        ),
        child: TexturedSurface(
          texture: 'paper',
          top: EntroColors.paper,
          bottom: Color.lerp(EntroColors.paper, EntroColors.labelBorder, 0.25)!,
          tint: 0.75,
          borderRadius: radius,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.name,
                    style: titleStyle(
                      color: EntroColors.ink,
                      size: 21,
                    ).copyWith(shadows: engravedOnLight),
                  ),
                  const SizedBox(height: 4),
                  Text(details, style: bodyStyle(color: EntroColors.inkMuted)),
                  const SizedBox(height: 18),
                  EntroRaisedButton(
                    label: l10n.actionUsedUp,
                    primary: true,
                    onPressed: close,
                  ),
                  const SizedBox(height: 10),
                  _Pair(
                    first: EntroRaisedButton(
                      label: l10n.actionUseSome,
                      onPressed: close,
                    ),
                    second: EntroRaisedButton(
                      label: l10n.actionThrownAway,
                      onPressed: close,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Pair(
                    first: EntroRaisedButton(
                      label: l10n.actionMove,
                      onPressed: close,
                    ),
                    second: EntroRaisedButton(
                      label: l10n.actionEdit,
                      onPressed: close,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two buttons side by side, stacked when large text would squeeze them.
class _Pair extends StatelessWidget {
  const _Pair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.4) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, const SizedBox(height: 10), second],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
        ],
      ),
    );
  }
}

/// A button standing out from the paper, lit from the top; pressing it
/// pushes it into the surface.
class EntroRaisedButton extends StatefulWidget {
  const EntroRaisedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Primary buttons are made of dark wood with cream lettering, the others
  /// of card.
  final bool primary;

  @override
  State<EntroRaisedButton> createState() => _EntroRaisedButtonState();
}

class _EntroRaisedButtonState extends State<EntroRaisedButton> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(EntroRadii.button);
    final primary = widget.primary;
    final top = primary ? EntroColors.woodDarkTop : const Color(0xFFFFFCF2);
    final bottom = primary
        ? EntroColors.woodDarkBottom
        : const Color(0xFFE6DBBE);
    final colors = _pressed
        ? [Color.lerp(bottom, Colors.black, 0.12)!, top]
        : [Color.lerp(top, Colors.white, 0.35)!, top, bottom];
    final stops = _pressed ? [0.0, 1.0] : [0.0, 0.06, 1.0];

    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          constraints: const BoxConstraints(minHeight: 46),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: primary
                  ? const Color(0xFF2A190B)
                  : const Color(0xFFB3A57F),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
              stops: stops,
            ),
            boxShadow: _pressed
                ? const []
                : [EntroShadows.raised.toBoxShadow()],
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: bodyStyle(
              color: primary ? EntroColors.cream : EntroColors.ink,
              size: EntroSizes.body,
              weight: FontWeight.w600,
            ).copyWith(shadows: primary ? engravedOnDark : engravedOnLight),
          ),
        ),
      ),
    );
  }
}
