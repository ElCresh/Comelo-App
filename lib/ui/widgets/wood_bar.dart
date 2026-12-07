import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../theme/comelo_theme.dart';
import 'textured_surface.dart';

/// Title bar made of dark wood, with the title engraved into it.
class WoodBar extends StatelessWidget implements PreferredSizeWidget {
  const WoodBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.status,
  });

  final String title;

  /// Buttons at the right end of the bar; the title stays centred.
  final List<Widget> actions;

  /// A line under the title, such as the sync status; the bar grows by
  /// [statusHeight] to hold it.
  final Widget? status;

  static const double height = 52;

  static const double statusHeight = 24;

  /// The width of one button of [actions].
  static const double _actionWidth = 48;

  @override
  Size get preferredSize =>
      Size.fromHeight(status == null ? height : height + statusHeight);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: DecoratedBox(
        // The bar sits above the wall: it casts its shadow downwards.
        decoration: BoxDecoration(
          boxShadow: [ComeloShadows.shelf.toBoxShadow()],
        ),
        child: TexturedSurface(
          texture: 'wood-dark',
          top: ComeloColors.woodDarkTop,
          bottom: ComeloColors.woodDarkBottom,
          tint: 0.42,
          turnGrain: true,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xE61E1108))),
            ),
            child: SafeArea(
              bottom: false,
              child: Container(
                height: preferredSize.height - 1,
                // Rounded lower edge of the board catches some light.
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0x1AFFFFFF))),
                ),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Expanded(child: _titleRow()),
                    if (status case final status?)
                      SizedBox(
                        height: statusHeight,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                          child: Center(child: status),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleRow() => Stack(
    alignment: Alignment.center,
    children: [
      Padding(
        // Room for the actions on both sides keeps the title
        // centred.
        padding: EdgeInsets.symmetric(
          horizontal: actions.isEmpty ? 16 : 4 + _actionWidth * actions.length,
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.6,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle(
              color: ComeloColors.cream,
              size: ComeloSizes.title + 2,
            ).copyWith(shadows: engravedOnDark, letterSpacing: 0.3),
          ),
        ),
      ),
      if (actions.isNotEmpty)
        Positioned(
          right: 4,
          top: 0,
          bottom: 0,
          child: Row(mainAxisSize: MainAxisSize.min, children: actions),
        ),
    ],
  );
}
