import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/server.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../widgets/pinned_note.dart';

/// The pinned note of the access screens, with the link to the source code
/// at the bottom.
class AuthNote extends StatelessWidget {
  const AuthNote({
    super.key,
    required this.children,
    this.centered = false,
    this.onRefresh,
  });

  final List<Widget> children;
  final bool centered;

  /// Called when the page is pulled down.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) => PinnedNote(
    centered: centered,
    onRefresh: onRefresh,
    footer: const SourceCodeLink(),
    children: children,
  );
}

/// Opens the source code of the server, or of the app while the server has
/// not told where its source is.
class SourceCodeLink extends ConsumerWidget {
  const SourceCodeLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source =
        ref.watch(instanceProvider).valueOrNull?.sourceUrl ?? comeloAppSource;
    return NoteLink(
      AppLocalizations.of(context)!.sourceCode,
      size: 13,
      onTap: () => ref.read(openUrlProvider)(Uri.parse(source)),
    );
  }
}
