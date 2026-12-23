import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr/qr.dart';

import '../l10n/app_localizations.dart';

/// Вміст QR-коду відмітки присутності: той самий 6-значний код, що й під ним, із позначкою застосунку.
String attendanceQrData(String code) => 'eeco-attendance:$code';

/// Код із зчитаного QR; `null` — це чужий QR-код.
String? attendanceCodeFromQr(String raw) => RegExp(r'^eeco-attendance:(\d{6})$').firstMatch(raw.trim())?.group(1);

/// QR-код чорним по білому з полем навколо (так він читається і в темній темі).
class QrView extends StatelessWidget {
  const QrView(this.data, {super.key, this.size = 240});
  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'QR',
        child: Container(
          width: size,
          height: size,
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: CustomPaint(painter: _QrPainter(data)),
        ),
      );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final qr = QrImage(QrCode(payload: QrPayload.fromString(data)));
    final n = qr.moduleCount;
    final cell = size.shortestSide / n;
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (qr.isDark(r, c)) canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + .5, cell + .5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}

/// Відкриває камеру й повертає вміст першого зчитаного QR (`null` — людина закрила екран). У тестах підміняється.
final qrScanProvider = Provider<Future<String?> Function(BuildContext)>(
    (ref) => (context) => Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const _ScanScreen())));

class _ScanScreen extends StatefulWidget {
  const _ScanScreen();

  @override
  State<_ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<_ScanScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.attendanceScanQr)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: Text(l.attendanceScanHint, textAlign: TextAlign.center)),
        Expanded(
          child: MobileScanner(
            onDetect: (capture) {
              final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
              if (value == null || _done || !mounted) return;
              _done = true;
              Navigator.of(context).pop(value);
            },
            errorBuilder: (context, error) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.attendanceScanNoCamera, textAlign: TextAlign.center))),
          ),
        ),
      ]),
    );
  }
}
