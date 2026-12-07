import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../theme/comelo_theme.dart';
import 'textured_surface.dart';

/// Title bar made of dark wood, with the title engraved into it.
class WoodBar extends StatelessWidget implements PreferredSizeWidget {
  const WoodBar({super.key, required this.title, this.action});

  final String title;

  /// A button at the right end of the bar; the title stays centred.
  final Widget? action;

  static const double height = 52;

  @override
  Size get preferredSize => const Size.fromHeight(height);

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
                height: height - 1,
                // Rounded lower edge of the board catches some light.
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0x1AFFFFFF))),
                ),
                alignment: Alignment.center,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      // Room for the action on both sides keeps the title
                      // centred.
                      padding: EdgeInsets.symmetric(
                        horizontal: action == null ? 16 : 52,
                      ),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.6,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              titleStyle(
                                color: ComeloColors.cream,
                                size: ComeloSizes.title + 2,
                              ).copyWith(
                                shadows: engravedOnDark,
                                letterSpacing: 0.3,
                              ),
                        ),
                      ),
                    ),
                    if (action != null)
                      Positioned(right: 4, top: 0, bottom: 0, child: action!),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
