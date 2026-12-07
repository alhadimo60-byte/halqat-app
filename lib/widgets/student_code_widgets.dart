import 'package:flutter/material.dart';
import 'package:qr/qr.dart';
import 'package:barcode/barcode.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:mobile_scanner/mobile_scanner.dart' hide Barcode;
import '../models.dart';
import '../app_provider.dart';

/// Renders a pure-Dart QR Code for a student code
class StudentQrCodeWidget extends StatelessWidget {
  final String code;
  final double size;
  final Color color;
  final Color backgroundColor;

  const StudentQrCodeWidget({
    super.key,
    required this.code,
    this.size = 140,
    this.color = const Color(0xFF065F46),
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    if (code.trim().isEmpty) {
      return Container(
        width: size,
        height: size,
        color: Colors.grey[200],
        child: const Center(
          child: Text('لا يوجد كود', style: TextStyle(fontSize: 11)),
        ),
      );
    }

    try {
      final qrCode = QrCode.fromData(
        data: code.trim(),
        errorCorrectLevel: QrErrorCorrectLevel.M,
      );
      final qrImage = QrImage(qrCode);

      return Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: CustomPaint(
          painter: _QrPainter(qrImage, color: color),
        ),
      );
    } catch (_) {
      return Container(
        width: size,
        height: size,
        color: Colors.grey[100],
        child: const Center(
          child: Text('تعذر توليد QR', style: TextStyle(fontSize: 10)),
        ),
      );
    }
  }
}

class _QrPainter extends CustomPainter {
  final QrImage qrImage;
  final Color color;

  _QrPainter(this.qrImage, {required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final count = qrImage.moduleCount;
    final moduleSize = size.width / count;

    for (int x = 0; x < count; x++) {
      for (int y = 0; y < count; y++) {
        if (qrImage.isDark(y, x)) {
          final rect = Rect.fromLTWH(
            x * moduleSize,
            y * moduleSize,
            moduleSize + 0.1,
            moduleSize + 0.1,
          );
          canvas.drawRect(rect, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.qrImage != qrImage || oldDelegate.color != color;
}

/// Renders a pure-Dart Code128 Barcode for a student
class StudentBarcodeWidget extends StatelessWidget {
  final String code;
  final double width;
  final double height;
  final Color color;

  const StudentBarcodeWidget({
    super.key,
    required this.code,
    this.width = 200,
    this.height = 54,
    this.color = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    if (code.trim().isEmpty) return const SizedBox.shrink();

    try {
      final bc = Barcode.code128();
      final drawing = bc.make(
        code.trim(),
        width: width,
        height: height,
        drawText: true,
      );

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: Size(width, height - 16),
              painter: _BarcodePainter(drawing, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              code,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: color,
              ),
            ),
          ],
        ),
      );
    } catch (_) {
      return Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        child: Text(code, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    }
  }
}

class _BarcodePainter extends CustomPainter {
  final Iterable<BarcodeElement> elements;
  final Color color;

  _BarcodePainter(this.elements, {required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (final elem in elements) {
      if (elem is BarcodeBar) {
        if (elem.black) {
          canvas.drawRect(
            Rect.fromLTWH(elem.left, elem.top, elem.width, elem.height),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) => true;
}

/// Dialog to preview and print Student ID Card with QR & Barcode
void showStudentIdCardDialog(
  BuildContext context,
  StudentModel student,
  CircleModel circle,
) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.badge, color: Color(0xFF047857)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'بطاقة وقيد الطالب',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ID Card View
            Container(
              width: 320,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF065F46), Color(0xFF047857)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF047857).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.menu_book, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'حلقات القربات',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              'بطاقة قيد الطالب القرآنية',
                              style: TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Student Info Box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          student.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF065F46),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${circle.name} • المعلم: ${circle.teacherName}',
                          style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                          textAlign: TextAlign.center,
                        ),
                        const Divider(height: 16),
                        // QR Code
                        StudentQrCodeWidget(code: student.studentCode, size: 120),
                        const SizedBox(height: 10),
                        // Barcode
                        StudentBarcodeWidget(code: student.studentCode, width: 190, height: 48),
                        const SizedBox(height: 6),
                        Text(
                          'هاتف ولي الأمر: ${student.guardianPhone}',
                          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('إغلاق'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF047857),
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.print, size: 16),
          label: const Text('طباعة البطاقة'),
          onPressed: () => _printStudentCard(student, circle),
        ),
      ],
    ),
  );
}

Future<void> _printStudentCard(StudentModel student, CircleModel circle) async {
  final pdf = pw.Document();
  final fontBold = await PdfGoogleFonts.cairoBold();
  final fontRegular = await PdfGoogleFonts.cairoRegular();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a6,
      theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
      build: (pw.Context ctx) {
        return pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Center(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.green900, width: 2),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Text('حلقات القربات لتعليم القرآن الكريم',
                      style: pw.TextStyle(font: fontBold, fontSize: 13, color: PdfColors.green900)),
                  pw.Text('بطاقة قيد الطالب',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                  pw.Divider(thickness: 1, color: PdfColors.green900),
                  pw.SizedBox(height: 4),
                  pw.Text(student.name,
                      style: pw.TextStyle(font: fontBold, fontSize: 14)),
                  pw.Text('الحلقة: ${circle.name}',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('رقم القيد: ${student.studentCode}',
                      style: pw.TextStyle(font: fontBold, fontSize: 11, color: PdfColors.green900)),
                  pw.SizedBox(height: 10),
                  pw.BarcodeWidget(
                    barcode: Barcode.qrCode(),
                    data: student.studentCode,
                    width: 90,
                    height: 90,
                  ),
                  pw.SizedBox(height: 8),
                  pw.BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: student.studentCode,
                    width: 150,
                    height: 35,
                    drawText: false,
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text('هاتف ولي الأمر: ${student.guardianPhone}',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
    name: 'card_${student.studentCode}',
  );
}

/// Instant Attendance Scanner Dialog via QR / Barcode with Camera and Manual Support
void showQuickAttendanceScannerDialog(
  BuildContext context, {
  bool startWithCamera = false,
}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => QuickAttendanceScannerDialog(startWithCamera: startWithCamera),
  );
}

class QuickAttendanceScannerDialog extends StatefulWidget {
  final bool startWithCamera;

  const QuickAttendanceScannerDialog({
    super.key,
    this.startWithCamera = false,
  });

  @override
  State<QuickAttendanceScannerDialog> createState() =>
      _QuickAttendanceScannerDialogState();
}

class _QuickAttendanceScannerDialogState
    extends State<QuickAttendanceScannerDialog> {
  final TextEditingController _inputCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  MobileScannerController? _cameraController;
  bool _isCameraActive = false;
  bool _isTorchOn = false;
  bool _isProcessingScan = false;

  StudentModel? _scannedStudent;
  String _feedbackMessage =
      'وجّه الكاميرا نحو باركود أو QR الطالب، أو اكتب الرمز أدناه:';
  bool _isSuccess = true;
  final List<Map<String, dynamic>> _recentAttendance = [];

  @override
  void initState() {
    super.initState();
    if (widget.startWithCamera) {
      _startCamera();
    }
  }

  void _startCamera() {
    setState(() {
      _isCameraActive = true;
      _cameraController ??= MobileScannerController();
    });
  }

  Future<void> _stopCamera() async {
    final controller = _cameraController;
    setState(() {
      _isCameraActive = false;
      _isTorchOn = false;
      _cameraController = null;
    });
    if (controller != null) {
      await controller.dispose();
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _inputCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleCode(String rawCode, AppProvider provider) {
    final query = rawCode.trim().toLowerCase();
    if (query.isEmpty) return;

    final matched = provider.allStudents.where((s) {
      final sCode = s.studentCode.trim().toLowerCase();
      return sCode == query ||
          sCode.endsWith(query) ||
          s.id.toString() == query;
    }).toList();

    if (matched.isNotEmpty) {
      final student = matched.first;
      setState(() {
        _scannedStudent = student;
        _feedbackMessage = 'تم التعرف على الطالب بنجاح! اختر حالة التحضير:';
        _isSuccess = true;
        _inputCtrl.clear();
      });
    } else {
      setState(() {
        _scannedStudent = null;
        _feedbackMessage = 'لم يتم العثور على طالب بالرمز: "$rawCode"';
        _isSuccess = false;
        _inputCtrl.clear();
      });
    }
  }

  void _onDetect(BarcodeCapture capture, AppProvider provider) {
    if (_isProcessingScan) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final code = barcodes.first.rawValue ?? barcodes.first.displayValue;
    if (code == null || code.trim().isEmpty) return;

    _isProcessingScan = true;
    _handleCode(code.trim(), provider);

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isProcessingScan = false;
        });
      }
    });
  }

  void _recordAttendance(AppProvider provider, String status) {
    if (_scannedStudent == null) return;
    final student = _scannedStudent!;

    provider.updateAttendanceStatus(
      student.id,
      status,
      circleId: student.circleId,
    );

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _recentAttendance.insert(0, {
        'name': student.name,
        'code': student.studentCode,
        'circle': student.circleName,
        'status': status,
        'time': timeStr,
      });
      _feedbackMessage = 'تم تسجيل (${student.name}) كـ "$status" بنجاح!';
      _isSuccess = true;
      _scannedStudent = null;
    });

    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFF047857),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'التحضير السريع (مسح الرمز)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          provider.attendanceFullDisplayDate,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    tooltip: 'إغلاق',
                    onPressed: () {
                      _stopCamera();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Camera Toggle Button & Camera Viewport
                    if (!_isCameraActive) ...[
                      ElevatedButton.icon(
                        onPressed: _startCamera,
                        icon: const Icon(Icons.camera_alt_rounded, size: 20),
                        label: const Text(
                          'تشغيل الكاميرا لقراءة الكود',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF047857),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ] else ...[
                      // Camera Controls Row
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _stopCamera,
                              icon: const Icon(Icons.videocam_off_rounded, size: 18, color: Colors.red),
                              label: const Text(
                                'إيقاف تشغيل الكاميرا',
                                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red, width: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'فلاش',
                            icon: Icon(_isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded),
                            onPressed: () {
                              _cameraController?.toggleTorch();
                              setState(() => _isTorchOn = !_isTorchOn);
                            },
                          ),
                          const SizedBox(width: 4),
                          IconButton.filledTonal(
                            tooltip: 'قلب الكاميرا',
                            icon: const Icon(Icons.flip_camera_ios_rounded),
                            onPressed: () => _cameraController?.switchCamera(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Camera Preview Box
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          height: 220,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF047857), width: 2),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              MobileScanner(
                                controller: _cameraController,
                                onDetect: (capture) => _onDetect(capture, provider),
                              ),
                              // Visual Aiming Reticle
                              Container(
                                width: 200,
                                height: 130,
                                decoration: BoxDecoration(
                                  border: Border.all(color: const Color(0xFF10B981), width: 2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'وجّه الكاميرا نحو باركود أو QR الطالب',
                                    style: TextStyle(color: Colors.white, fontSize: 11),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Manual / Barcode Gun Input Field
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            focusNode: _focusNode,
                            textDirection: TextDirection.ltr,
                            autofocus: !widget.startWithCamera,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.keyboard_alt_rounded, color: Color(0xFF047857), size: 20),
                              hintText: 'أو أدخل الرمز يدوياً / قارئ الباركود',
                              hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFF047857), width: 1.5),
                              ),
                            ),
                            onSubmitted: (val) => _handleCode(val, provider),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFF047857),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.search_rounded, color: Colors.white, size: 20),
                          tooltip: 'بحث بالرمز',
                          onPressed: () => _handleCode(_inputCtrl.text, provider),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Feedback Message
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _isSuccess ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _isSuccess ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isSuccess ? Icons.info_outline_rounded : Icons.warning_amber_rounded,
                            size: 16,
                            color: _isSuccess ? const Color(0xFF065F46) : const Color(0xFFB91C1C),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _feedbackMessage,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _isSuccess ? const Color(0xFF065F46) : const Color(0xFFB91C1C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scanned Student Action Card
                    if (_scannedStudent != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF10B981), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981).withValues(alpha: 0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: const Color(0xFF047857),
                                  child: Text(
                                    _scannedStudent!.name.isNotEmpty
                                        ? _scannedStudent!.name.substring(0, 1)
                                        : 'ط',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _scannedStudent!.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      Text(
                                        'حلقة: ${_scannedStudent!.circleName} | كود: ${_scannedStudent!.studentCode}',
                                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () => setState(() => _scannedStudent = null),
                                  tooltip: 'إلغاء التحديد',
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            const Text(
                              'اختر حالة الحضور للطالب:',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _recordAttendance(provider, 'حاضر'),
                                    icon: const Icon(Icons.check_circle_rounded, size: 16),
                                    label: const Text('حاضر', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF059669),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _recordAttendance(provider, 'متأخر'),
                                    icon: const Icon(Icons.access_time_filled_rounded, size: 16),
                                    label: const Text('متأخر', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFD97706),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _recordAttendance(provider, 'غائب'),
                                    icon: const Icon(Icons.cancel_rounded, size: 16),
                                    label: const Text('غائب', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC2626),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Recent Attendance History
                    if (_recentAttendance.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.history_rounded, size: 16, color: Color(0xFF047857)),
                          const SizedBox(width: 6),
                          Text(
                            'الطلاب المحضرون في هذه الجلسة (${_recentAttendance.length}):',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 140),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(6),
                          itemCount: _recentAttendance.length,
                          separatorBuilder: (_, __) => const Divider(height: 6),
                          itemBuilder: (ctx, idx) {
                            final item = _recentAttendance[idx];
                            final st = item['status'] as String;
                            final stColor = st == 'حاضر'
                                ? const Color(0xFF059669)
                                : st == 'متأخر'
                                    ? const Color(0xFFD97706)
                                    : const Color(0xFFDC2626);

                            return Row(
                              children: [
                                Text(
                                  item['time'] ?? '',
                                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${item['name']} (${item['circle']})',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: stColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    st,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: stColor,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Dialog Footer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      _stopCamera();
                      Navigator.pop(context);
                    },
                    child: const Text('إغلاق النافذة'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
