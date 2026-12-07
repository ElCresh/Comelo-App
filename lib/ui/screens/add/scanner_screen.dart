import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../l10n/app_localizations.dart';
import '../../../sync/rules/barcode.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/textured_surface.dart';
import '../../widgets/wood_bar.dart';

/// The kind of a code read by the camera.
enum ScannedFormat { ean8, ean13, upcA, other }

/// A code read by the camera, as it was read.
class ScannedCode {
  const ScannedCode(this.value, this.format);

  final String value;
  final ScannedFormat format;
}

/// Why the camera cannot read.
enum ScanProblem { denied, unavailable }

/// The camera: its picture, the codes it reads and its torch.
abstract interface class BarcodeSource {
  /// The camera picture. Every code read goes to [onRead], also the same
  /// one many times; a camera that cannot start goes to [onProblem].
  Widget preview({
    required ValueChanged<ScannedCode> onRead,
    required ValueChanged<ScanProblem> onProblem,
  });

  Future<void> toggleTorch();

  /// Stops the camera.
  Future<void> dispose();
}

/// Makes the camera of one scanner screen.
final barcodeSourceProvider = Provider<BarcodeSource Function()>(
  (ref) => CameraBarcodeSource.new,
);

/// The camera of the phone, through mobile_scanner (CameraX and ML Kit on
/// Android).
class CameraBarcodeSource implements BarcodeSource {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean8,
      BarcodeFormat.ean13,
      BarcodeFormat.upcA,
    ],
  );
  VoidCallback? _errors;

  @override
  Widget preview({
    required ValueChanged<ScannedCode> onRead,
    required ValueChanged<ScanProblem> onProblem,
  }) {
    if (_errors == null) {
      final errors = _errors = () {
        final error = _controller.value.error;
        if (error == null) return;
        onProblem(
          error.errorCode == MobileScannerErrorCode.permissionDenied
              ? ScanProblem.denied
              : ScanProblem.unavailable,
        );
      };
      _controller.addListener(errors);
    }
    return MobileScanner(
      controller: _controller,
      onDetect: (capture) {
        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue;
          if (value != null) onRead(ScannedCode(value, _format(barcode)));
        }
      },
      // The screen says what went wrong.
      errorBuilder: (_, _) => const SizedBox.expand(),
    );
  }

  static ScannedFormat _format(Barcode barcode) => switch (barcode.format) {
    BarcodeFormat.ean8 => ScannedFormat.ean8,
    BarcodeFormat.ean13 => ScannedFormat.ean13,
    BarcodeFormat.upcA => ScannedFormat.upcA,
    _ => ScannedFormat.other,
  };

  @override
  Future<void> toggleTorch() => _controller.toggleTorch();

  @override
  Future<void> dispose() async {
    if (_errors case final errors?) _controller.removeListener(errors);
    await _controller.dispose();
  }
}

/// Opens the scanner; the code read, or null when the person goes back.
Future<String?> showScanner(BuildContext context) => Navigator.of(
  context,
).push<String>(MaterialPageRoute(builder: (_) => const ScannerScreen()));

/// How long the code read stays on screen before the scanner closes.
const _shownFor = Duration(milliseconds: 500);

const _formats = {ScannedFormat.ean8, ScannedFormat.ean13, ScannedFormat.upcA};

/// The camera with a viewfinder. Closes with the first EAN-8, EAN-13 or
/// UPC-A code read, as it was read; codes read after it are ignored.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  late final BarcodeSource _source = ref.read(barcodeSourceProvider)();
  String? _code;
  ScanProblem? _problem;
  Timer? _close;

  @override
  void dispose() {
    _close?.cancel();
    _source.dispose();
    super.dispose();
  }

  void _read(ScannedCode code) {
    if (_code != null || _problem != null) return;
    if (!_formats.contains(code.format)) return;
    if (normalizeBarcode(code.value) == null) return;
    setState(() => _code = code.value);
    _close = Timer(_shownFor, () {
      // Left meanwhile (close, by hand, system back): the route is on its
      // way out but still mounted, and a pop would close the page below.
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(code.value);
      }
    });
  }

  void _failed(ScanProblem problem) {
    if (_code != null || _problem == problem) return;
    setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final problem = _problem;
    return Scaffold(
      backgroundColor: Color.alphaBlend(
        context.palette.woodVeil,
        ComeloColors.woodDarkBottom,
      ),
      appBar: _BarWithClose(title: l10n.scannerTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: problem == null
                ? _camera(l10n)
                : _Problem(
                    problem == ScanProblem.denied
                        ? l10n.scannerDenied
                        : l10n.scannerUnavailable,
                  ),
          ),
          _BottomBar(
            byHand: l10n.scannerByHand,
            torch: problem == null ? l10n.scannerTorch : null,
            onTorch: _source.toggleTorch,
            onByHand: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _camera(AppLocalizations l10n) => LayoutBuilder(
    key: const ValueKey('scanner-camera'),
    builder: (context, constraints) {
      final size = constraints.biggest;
      final frame = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.42),
        width: (size.width - 48).clamp(0, 300),
        height: 170,
      );
      final code = _code;
      return Stack(
        children: [
          Positioned.fill(
            child: _source.preview(onRead: _read, onProblem: _failed),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _ViewfinderPainter(frame)),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: size.height - frame.top + 12,
            child: Text(
              l10n.scannerHint,
              textAlign: TextAlign.center,
              style: bodyStyle(
                color: ComeloColors.cream,
                size: 16,
                weight: FontWeight.w600,
              ).copyWith(shadows: _onCamera),
            ),
          ),
          if (code != null)
            Positioned(
              left: 40,
              right: 40,
              top: frame.bottom + 28,
              child: Transform.rotate(
                angle: -0.02,
                child: _CodeRead(code: code, l10n: l10n),
              ),
            ),
        ],
      );
    },
  );
}

/// A dark halo that keeps light text readable on any picture.
const _onCamera = [Shadow(color: ComeloColors.shelfEdgeDark, blurRadius: 6)];

/// The title bar with a button that closes the scanner.
class _BarWithClose extends StatelessWidget implements PreferredSizeWidget {
  const _BarWithClose({required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(WoodBar.height);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // An empty action on the right keeps the title centred.
      WoodBar(title: title, actions: const [SizedBox(width: 48)]),
      Positioned(
        left: 4,
        top: 0,
        bottom: 0,
        child: SafeArea(
          bottom: false,
          child: CloseButton(color: ComeloColors.cream),
        ),
      ),
    ],
  );
}

/// The dimmed picture around the viewfinder, its cream corners and the
/// cream reading line across it.
class _ViewfinderPainter extends CustomPainter {
  const _ViewfinderPainter(this.frame);

  final Rect frame;

  static const _radius = 16.0;
  static const _corner = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final window = RRect.fromRectAndRadius(
      frame,
      const Radius.circular(_radius),
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(window),
      Paint()..color = ComeloColors.sheetBarrier,
    );

    final l = frame.left, t = frame.top, r = frame.right, b = frame.bottom;
    const arc = Radius.circular(_radius);
    final corners = [
      Path()
        ..moveTo(l, t + _corner)
        ..lineTo(l, t + _radius)
        ..arcToPoint(Offset(l + _radius, t), radius: arc)
        ..lineTo(l + _corner, t),
      Path()
        ..moveTo(r - _corner, t)
        ..lineTo(r - _radius, t)
        ..arcToPoint(Offset(r, t + _radius), radius: arc)
        ..lineTo(r, t + _corner),
      Path()
        ..moveTo(r, b - _corner)
        ..lineTo(r, b - _radius)
        ..arcToPoint(Offset(r - _radius, b), radius: arc)
        ..lineTo(r - _corner, b),
      Path()
        ..moveTo(l + _corner, b)
        ..lineTo(l + _radius, b)
        ..arcToPoint(Offset(l, b - _radius), radius: arc)
        ..lineTo(l, b - _corner),
    ];
    final edge = Paint()
      ..color = ComeloColors.shelfEdgeDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final corner = Paint()
      ..color = ComeloColors.cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final path in corners) {
      canvas
        ..drawPath(path, edge)
        ..drawPath(path, corner);
    }

    final y = frame.center.dy;
    final from = Offset(l + 14, y), to = Offset(r - 14, y);
    canvas
      ..drawLine(
        from,
        to,
        Paint()
          ..color = ComeloColors.cream.withValues(alpha: 0.5)
          ..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawLine(
        from,
        to,
        Paint()
          ..color = ComeloColors.cream
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_ViewfinderPainter old) => old.frame != frame;
}

/// A paper label stuck under the viewfinder.
class _Label extends StatelessWidget {
  const _Label({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      color: context.palette.label,
      borderRadius: BorderRadius.circular(ComeloRadii.label),
      border: Border.all(color: context.palette.labelBorder),
      boxShadow: [ComeloShadows.raised.toBoxShadow()],
    ),
    child: child,
  );
}

/// The code read, while the scanner closes.
class _CodeRead extends StatelessWidget {
  const _CodeRead({required this.code, required this.l10n});

  final String code;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: _Label(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 18, color: context.palette.ink),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.scannerCodeRead,
                  style: bodyStyle(size: 14, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              code,
              style: bodyStyle(size: 24, weight: FontWeight.w600).copyWith(
                letterSpacing: 2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.scannerOpening,
            textAlign: TextAlign.center,
            style: bodyStyle(color: context.palette.inkMuted, size: 13),
          ),
        ],
      ),
    ),
  );
}

/// Why the camera cannot read, on the pantry wall instead of a black
/// picture.
class _Problem extends StatelessWidget {
  const _Problem(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => TexturedSurface(
    texture: 'wall',
    top: ComeloColors.wallTop,
    bottom: ComeloColors.wallBottom,
    tint: 0.5,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: _Label(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.no_photography_outlined,
                size: 32,
                color: context.palette.ink,
              ),
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: bodyStyle(size: ComeloSizes.body),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The dark wooden bar under the camera: the torch and the way to type the
/// code by hand.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.byHand,
    required this.torch,
    required this.onTorch,
    required this.onByHand,
  });

  final String byHand;

  /// The label of the torch button; null hides it.
  final String? torch;
  final VoidCallback onTorch;
  final VoidCallback onByHand;

  @override
  Widget build(BuildContext context) {
    final torch = this.torch;
    return TexturedSurface(
      texture: 'wood-dark',
      top: ComeloColors.woodDarkTop,
      bottom: ComeloColors.woodDarkBottom,
      tint: 0.42,
      turnGrain: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ComeloColors.barEdgeLight)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Row(
              children: [
                if (torch != null) ...[
                  ComeloRaisedButton.icon(
                    key: const ValueKey('scanner-torch'),
                    icon: Icons.flashlight_on_outlined,
                    semanticLabel: torch,
                    onPressed: onTorch,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ComeloRaisedButton(label: byHand, onPressed: onByHand),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
