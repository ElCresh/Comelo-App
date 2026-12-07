import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../theme/comelo_theme.dart';

/// A household written by hand on a paper label stuck to a note; the
/// household in use is a post-it marked with [activeText].
class HouseholdLabel extends StatelessWidget {
  const HouseholdLabel({
    super.key,
    required this.name,
    required this.activeText,
    this.tilt = 0,
    this.active = false,
    this.onTap,
  });

  final String name;

  /// Shown next to the tick on the household in use.
  final String activeText;

  /// Rotation in radians, small, so the labels look stuck by hand.
  final double tilt;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Transform.rotate(
          angle: tilt,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            decoration: BoxDecoration(
              color: active ? ComeloColors.postit : context.palette.label,
              borderRadius: BorderRadius.circular(ComeloRadii.label),
              border: Border.all(
                color: active
                    ? ComeloColors.shelfBrass
                    : context.palette.labelBorder,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  offset: Offset(1, 2),
                  blurRadius: 3,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: handStyle(color: context.palette.ink, size: 24),
                  ),
                ),
                if (active) ...[
                  Icon(Icons.check, size: 20, color: context.palette.ink),
                  const SizedBox(width: 4),
                  Text(
                    activeText,
                    style: bodyStyle(size: 13, weight: FontWeight.w600),
                  ),
                ] else
                  Icon(
                    Icons.chevron_right,
                    size: 22,
                    color: context.palette.inkMuted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
