import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import '../app_provider.dart';
import '../models.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/student_code_widgets.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String _filterStatus = 'all'; // 'all', 'حاضر', 'غائب', 'متأخر', 'معذور'

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isAdmin = provider.isAdmin;
    final isParent = provider.isParent;
    final currentStudents = provider.selectedAttendanceCircleId == 0
        ? provider.students
        : provider.students
            .where((s) => s.circleId == provider.selectedAttendanceCircleId)
            .toList();

    // Map of student attendance for the selected session and date
    final attendanceMap = <int, AttendanceModel>{};
    for (var s in currentStudents) {
      attendanceMap[s.id] = provider.getOrCreateAttendance(
        s.id,
        s.circleId,
        session: provider.selectedSession,
      );
    }

    // Counts
    final presentCount =
        attendanceMap.values.where((a) => a.status == 'حاضر').length;
    final absentCount =
        attendanceMap.values.where((a) => a.status == 'غائب').length;
    final lateCount =
        attendanceMap.values.where((a) => a.status == 'متأخر').length;
    final excusedCount =
        attendanceMap.values.where((a) => a.status == 'معذور').length;
    final totalCount = currentStudents.length;

    // Filter students based on status
    final filteredStudents = currentStudents.where((s) {
      if (_filterStatus == 'all') return true;
      final att = attendanceMap[s.id];
      return att?.status == _filterStatus;
    }).toList();

    final isAllCircles = provider.selectedAttendanceCircleId == 0;
    final circle = isAllCircles
        ? CircleModel(
            id: 0,
            name: 'جميع الحلقات معاً',
            teacherName: 'إدارة ومشرفو الحلقات',
            timing: 'المغرب والعشاء',
            category: 'عام',
            location: 'المجمع',
            maxCapacity: provider.students.length,
            description: 'جميع طلاب حلقات القرآن الكريم والتعليم الشرعي',
          )
        : provider.circles.firstWhere(
            (c) => c.id == provider.selectedAttendanceCircleId,
            orElse: () => provider.circles.isNotEmpty
                ? provider.circles.first
                : CircleModel(
                    id: 1,
                    name: 'الحلقة',
                    teacherName: '',
                    timing: '',
                    category: '',
                    location: '',
                    maxCapacity: 20,
                    description: '',
                  ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isParent ? 'تحضير ومتابعة الطالب' : 'تحضير حلقات القرآن الكريم',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF065F46),
        foregroundColor: Colors.white,
        actions: [
          // Camera / Scanner button in AppBar
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.camera_alt_outlined),
              tooltip: 'التحضير بالكاميرا والباركود',
              onPressed: () => showQuickAttendanceScannerDialog(context, startWithCamera: true),
            ),
          // Custom Date Range Report Button
          IconButton(
            icon: const Icon(Icons.date_range),
            tooltip: 'تقرير فترة محددة (من - إلى)',
            onPressed: () => _showDateRangeReportDialog(context),
          ),
          // Monthly Summary Report
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'الإحصائيات الشهرية للحضور',
            onPressed: () => _showMonthlyReportDialog(context),
          ),
          // Export Popup
          PopupMenuButton<String>(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'تصدير بيانات اليوم الحالي',
            onSelected: (val) {
              if (val == 'excel') {
                _exportToExcel(context, currentStudents, attendanceMap, circle);
              } else if (val == 'pdf') {
                _exportToPdf(context, currentStudents, attendanceMap, circle);
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'excel',
                child: Row(
                  children: [
                    Icon(Icons.table_chart, color: Color(0xFF047857), size: 20),
                    SizedBox(width: 8),
                    Text('تصدير كملف Excel (CSV)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'pdf',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text('تصدير وطباعة PDF'),
                  ],
                ),
              ),
            ],
          ),
          const UserAppBarActions(),
        ],
      ),
      // Floating Action Button for Quick QR/Barcode Attendance
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => showQuickAttendanceScannerDialog(context, startWithCamera: true),
              backgroundColor: const Color(0xFF047857),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('تحضير بالكاميرا / الباركود'),
            )
          : null,
      body: Column(
        children: [
          if (isParent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFFFEF3C7),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF92400E), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سجل التحضير اليومي للطالب المربوط بحسابك في حلقة المغرب وحلقة العشاء.',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF92400E),
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
          else
            const ReadOnlyBanner(),

          // Circle Selector Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                // All Circles Chip
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    avatar: Icon(
                      Icons.groups_rounded,
                      size: 16,
                      color: provider.selectedAttendanceCircleId == 0
                          ? Colors.white
                          : const Color(0xFF047857),
                    ),
                    label: Text('جميع الحلقات معاً (${provider.students.length})'),
                    selected: provider.selectedAttendanceCircleId == 0,
                    selectedColor: const Color(0xFF047857),
                    labelStyle: TextStyle(
                      color: provider.selectedAttendanceCircleId == 0
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: provider.selectedAttendanceCircleId == 0
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (_) => provider.setAttendanceCircle(0),
                  ),
                ),
                ...provider.circles.map((c) {
                  final selected = c.id == provider.selectedAttendanceCircleId;
                  final count = provider.students.where((s) => s.circleId == c.id).length;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text('${c.name} ($count)'),
                      selected: selected,
                      selectedColor: const Color(0xFF047857),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (_) => provider.setAttendanceCircle(c.id),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Session Switcher & Date Navigation Card (Mobile Friendly)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  // Two Sessions Switcher
                  Row(
                    children: [
                      const Text(
                        'الفترة:',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'المغرب',
                              label: Text('حلقة المغرب', style: TextStyle(fontSize: 11)),
                              icon: Icon(Icons.wb_twilight, size: 14),
                            ),
                            ButtonSegment(
                              value: 'العشاء',
                              label: Text('حلقة العشاء', style: TextStyle(fontSize: 11)),
                              icon: Icon(Icons.nightlight_round, size: 14),
                            ),
                          ],
                          selected: {provider.selectedSession},
                          onSelectionChanged: (val) {
                            if (val.isNotEmpty) {
                              provider.setSelectedSession(val.first);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 14),

                  // Hijri Date and Day Navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        tooltip: 'اليوم السابق',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => provider.shiftAttendanceDate(-1),
                      ),
                      Column(
                        children: [
                          Text(
                            provider.attendanceFullDisplayDate,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF065F46),
                            ),
                          ),
                          Text(
                            'الموافق: ${provider.attendanceDateString}م',
                            style: TextStyle(fontSize: 10.5, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        tooltip: 'اليوم التالي',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => provider.shiftAttendanceDate(1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Summary Stats Badges (Mobile Optimized: Horizontal Scroll or Wrap)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                _buildStatBadge('الكل', totalCount.toString(), Colors.blueGrey, 'all'),
                const SizedBox(width: 6),
                _buildStatBadge('حاضر', presentCount.toString(), Colors.green[700]!, 'حاضر'),
                const SizedBox(width: 6),
                _buildStatBadge('غائب', absentCount.toString(), Colors.red[700]!, 'غائب'),
                const SizedBox(width: 6),
                _buildStatBadge('متأخر', lateCount.toString(), Colors.amber[800]!, 'متأخر'),
                const SizedBox(width: 6),
                _buildStatBadge('معذور', excusedCount.toString(), Colors.blue[700]!, 'معذور'),
              ],
            ),
          ),

          // Mark All Present Bar (Admins only)
          if (isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'العدد: ${filteredStudents.length} طالب',
                    style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF047857),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => provider.markAllPresent(),
                    icon: const Icon(Icons.done_all, size: 14),
                    label: Text('تحضير الكل (${provider.selectedSession})',
                        style: const TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ),

          // Students Attendance List
          Expanded(
            child: filteredStudents.isEmpty
                ? Center(
                    child: Text(
                      _filterStatus == 'all'
                          ? 'لا يوجد طلاب مسجلون في هذه الحلقة'
                          : 'لا يوجد طلاب بحالة "$_filterStatus"',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];
                      final attendance = attendanceMap[student.id]!;
                      final isAbsent = attendance.status == 'غائب';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isAbsent
                                ? Colors.red.withValues(alpha: 0.3)
                                : Colors.grey.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                student.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14.5,
                                                ),
                                              ),
                                            ),
                                            if (isAllCircles)
                                              Container(
                                                margin: const EdgeInsets.only(right: 6),
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF047857)
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color: const Color(0xFF047857)
                                                        .withValues(alpha: 0.3),
                                                  ),
                                                ),
                                                child: Text(
                                                  student.circleName,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF047857),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            Icon(Icons.qr_code_2,
                                                size: 14,
                                                color: Colors.grey[700]),
                                            const SizedBox(width: 3),
                                            Text(
                                              'باركود: ${student.studentCode}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.grey[800],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '• ولي الأمر: ${student.guardianPhone}',
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey[600]),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(attendance.status)
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _getStatusColor(attendance.status),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      attendance.status,
                                      style: TextStyle(
                                        color: _getStatusColor(attendance.status),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Status Buttons for Admin (Mobile Responsive Segmented Row)
                              if (isAdmin) ...[
                                Row(
                                  children: ['حاضر', 'متأخر', 'غائب', 'معذور']
                                      .map((status) {
                                    final isSelected =
                                        attendance.status == status;
                                    final color = _getStatusColor(status);
                                    return Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 2),
                                        child: InkWell(
                                          onTap: () =>
                                              provider.updateAttendanceStatus(
                                                  student.id, status),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? color
                                                  : color.withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isSelected
                                                    ? color
                                                    : color.withValues(alpha: 0.3),
                                                width: isSelected ? 1.5 : 1,
                                              ),
                                            ),
                                            child: Text(
                                              status,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                                color: isSelected
                                                    ? Colors.white
                                                    : color,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],

                              // WhatsApp and SMS Notification for Absent Students
                              if (isAbsent &&
                                  student.guardianPhone.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.red[200]!),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.notifications_active,
                                          size: 15, color: Colors.red),
                                      const SizedBox(width: 6),
                                      const Expanded(
                                        child: Text(
                                          'إشعار الغياب:',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                      IconButton.filled(
                                        icon: const Icon(Icons.chat, size: 15),
                                        tooltip: 'إشعار عبر واتساب',
                                        constraints: const BoxConstraints(),
                                        style: IconButton.styleFrom(
                                          backgroundColor: const Color(0xFF25D366),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.all(5),
                                        ),
                                        onPressed: () => _notifyWhatsApp(
                                            context, student, circle, provider),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton.filled(
                                        icon: const Icon(Icons.sms, size: 15),
                                        tooltip: 'إشعار عبر SMS',
                                        constraints: const BoxConstraints(),
                                        style: IconButton.styleFrom(
                                          backgroundColor: Colors.blue[700],
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.all(5),
                                        ),
                                        onPressed: () => _notifySms(
                                            context, student, circle, provider),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(
      String label, String count, Color color, String filterKey) {
    final isSelected = _filterStatus == filterKey;
    return InkWell(
      onTap: () => setState(() => _filterStatus = filterKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minWidth: 54),
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: isSelected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _cleanPhone(String phone) {
    return phone.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  String _buildAbsenceMessage(
      StudentModel student, CircleModel circle, AppProvider provider) {
    return 'السلام عليكم ورحمة الله وبركاته\n'
        'المكرم ولي أمر الطالب: ${student.name} (رقم القيد: ${student.studentCode})\n'
        'نفيدكم بغياب ابنكم عن ${circle.name} (فترة ${provider.selectedSession}) ليوم ${provider.currentDayName} الموافق ${provider.attendanceHijriDateString}.\n'
        'نرجو التكرم بالاطمئنان عليه ومتابعة سبب الغياب حرصاً على استمراره وتميزه في حفظ كتاب الله.\n'
        'إدارة حلقات القربات';
  }

  Future<void> _notifyWhatsApp(BuildContext context, StudentModel student,
      CircleModel circle, AppProvider provider) async {
    final rawPhone = _cleanPhone(student.guardianPhone);
    if (rawPhone.isEmpty) return;

    final message = _buildAbsenceMessage(student, circle, provider);
    final url =
        'https://wa.me/$rawPhone?text=${Uri.encodeComponent(message)}';
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح واتساب: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _notifySms(BuildContext context, StudentModel student,
      CircleModel circle, AppProvider provider) async {
    final rawPhone = _cleanPhone(student.guardianPhone);
    if (rawPhone.isEmpty) return;

    final message = _buildAbsenceMessage(student, circle, provider);
    final url = 'sms:$rawPhone?body=${Uri.encodeComponent(message)}';
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح الرسائل القصيرة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Hijri Date Picker Dialog
  Future<HijriCalendar?> _showHijriDatePicker(
    BuildContext context, {
    required HijriCalendar initialDate,
    required String title,
  }) async {
    int year = initialDate.hYear;
    int month = initialDate.hMonth;
    int day = initialDate.hDay;

    const months = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الآخر',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];

    return showDialog<HijriCalendar>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final dummy = HijriCalendar();
          final daysInMonth = dummy.getDaysInMonth(year, month);
          if (day > daysInMonth) day = daysInMonth;

          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF047857).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.calendar_month,
                      color: Color(0xFF047857), size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF047857), Color(0xFF065F46)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF047857).withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'التاريخ الهجري المختار',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$day ${months[month - 1]} $year هـ',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<int>(
                            value: year,
                            decoration: InputDecoration(
                              labelText: 'السنة',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            items: [1444, 1445, 1446, 1447, 1448, 1449, 1450]
                                .map((y) => DropdownMenuItem(
                                    value: y,
                                    child: Text('$y هـ',
                                        style: const TextStyle(fontSize: 12))))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => year = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<int>(
                            value: month,
                            decoration: InputDecoration(
                              labelText: 'الشهر الهجري',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            items: List.generate(12, (i) => i + 1)
                                .map((m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(months[m - 1],
                                        style: const TextStyle(fontSize: 12))))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => month = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'اختر اليوم:',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey),
                        ),
                        Text(
                          '($daysInMonth يوماً في هذا الشهر)',
                          style:
                              const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      alignment: WrapAlignment.center,
                      children:
                          List.generate(daysInMonth, (i) => i + 1).map((d) {
                        final isSelected = d == day;
                        return InkWell(
                          onTap: () => setState(() => day = d),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF047857)
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF047857)
                                    : Colors.grey[300]!,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              '$d',
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, null),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF047857),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  final dummyCal = HijriCalendar();
                  final gDate = dummyCal.hijriToGregorian(year, month, day);
                  final res = HijriCalendar.fromDate(gDate);
                  Navigator.pop(ctx, res);
                },
                child: const Text('تأكيد واختيار'),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Custom Date Range Report Dialog (من - إلى)
  void _showDateRangeReportDialog(BuildContext context) {
    final provider = context.read<AppProvider>();
    final currentStudents = provider.selectedAttendanceCircleId == 0
        ? provider.students
        : provider.students
            .where((s) => s.circleId == provider.selectedAttendanceCircleId)
            .toList();

    const months = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الآخر',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];

    final nowH = HijriCalendar.now();
    final dummy = HijriCalendar();
    final startGreg = dummy.hijriToGregorian(nowH.hYear, nowH.hMonth, 1);
    HijriCalendar startHijri = HijriCalendar.fromDate(startGreg);
    HijriCalendar endHijri = HijriCalendar.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final startGregorian = startHijri.hijriToGregorian(
            startHijri.hYear,
            startHijri.hMonth,
            startHijri.hDay,
          );
          final endGregorian = endHijri.hijriToGregorian(
            endHijri.hYear,
            endHijri.hMonth,
            endHijri.hDay,
          );
          final startStr = DateFormat('yyyy-MM-dd').format(startGregorian);
          final endStr = DateFormat('yyyy-MM-dd').format(endGregorian);

          final startDisplay =
              '${startHijri.hDay} ${months[startHijri.hMonth - 1]} ${startHijri.hYear}هـ';
          final endDisplay =
              '${endHijri.hDay} ${months[endHijri.hMonth - 1]} ${endHijri.hYear}هـ';

          // Filter records in range
          final rangeRecords = provider.attendance.where((a) {
            return a.date.compareTo(startStr) >= 0 &&
                a.date.compareTo(endStr) <= 0;
          }).toList();

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.date_range, color: Color(0xFF047857)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تقرير الحضور لفترة مخصصة (هجري)',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'حساب نسبة الالتزام من الحضور والغياب فقط بدون التأخير',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Quick Hijri Presets
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ActionChip(
                            label: const Text('الشهر الحالي (هجري)',
                                style: TextStyle(fontSize: 11)),
                            avatar: const Icon(Icons.calendar_today, size: 14),
                            onPressed: () {
                              final now = HijriCalendar.now();
                              final sDate = dummy.hijriToGregorian(
                                  now.hYear, now.hMonth, 1);
                              setState(() {
                                startHijri = HijriCalendar.fromDate(sDate);
                                endHijri = HijriCalendar.now();
                              });
                            },
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            label: const Text('الشهر السابق (هجري)',
                                style: TextStyle(fontSize: 11)),
                            onPressed: () {
                              final now = HijriCalendar.now();
                              int prevM = now.hMonth - 1;
                              int prevY = now.hYear;
                              if (prevM < 1) {
                                prevM = 12;
                                prevY--;
                              }
                              final days = dummy.getDaysInMonth(prevY, prevM);
                              final sDate =
                                  dummy.hijriToGregorian(prevY, prevM, 1);
                              final eDate =
                                  dummy.hijriToGregorian(prevY, prevM, days);
                              setState(() {
                                startHijri = HijriCalendar.fromDate(sDate);
                                endHijri = HijriCalendar.fromDate(eDate);
                              });
                            },
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            label: const Text('آخر 30 يوماً',
                                style: TextStyle(fontSize: 11)),
                            onPressed: () {
                              setState(() {
                                startHijri = HijriCalendar.fromDate(
                                    DateTime.now()
                                        .subtract(const Duration(days: 30)));
                                endHijri = HijriCalendar.now();
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Date pickers row
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await _showHijriDatePicker(
                                ctx,
                                initialDate: startHijri,
                                title: 'تاريخ البداية (هجري)',
                              );
                              if (picked != null) {
                                setState(() => startHijri = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFF047857)
                                        .withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('من تاريخ (هجري):',
                                      style: TextStyle(
                                          fontSize: 10, color: Colors.grey)),
                                  Text(
                                    startDisplay,
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF065F46)),
                                  ),
                                  Text(startStr,
                                      style: TextStyle(
                                          fontSize: 9.5,
                                          color: Colors.grey[600])),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await _showHijriDatePicker(
                                ctx,
                                initialDate: endHijri,
                                title: 'تاريخ النهاية (هجري)',
                              );
                              if (picked != null) {
                                setState(() => endHijri = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFF047857)
                                        .withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('إلى تاريخ (هجري):',
                                      style: TextStyle(
                                          fontSize: 10, color: Colors.grey)),
                                  Text(
                                    endDisplay,
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF065F46)),
                                  ),
                                  Text(endStr,
                                      style: TextStyle(
                                          fontSize: 9.5,
                                          color: Colors.grey[600])),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Results Table
                    DataTable(
                      columnSpacing: 10,
                      columns: const [
                        DataColumn(
                            label: Text('الطالب',
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('حضور',
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('غياب',
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('تأخر',
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('النسبة',
                                style: TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.bold))),
                      ],
                      rows: currentStudents.map((s) {
                        final studentRecs = rangeRecords
                            .where((a) => a.studentId == s.id)
                            .toList();
                        final p =
                            studentRecs.where((a) => a.status == 'حاضر').length;
                        final ab =
                            studentRecs.where((a) => a.status == 'غائب').length;
                        final l =
                            studentRecs.where((a) => a.status == 'متأخر').length;
                        final relevantTotal = p + ab;
                        final rate = relevantTotal > 0
                            ? ((p / relevantTotal) * 100).round()
                            : 100;

                        return DataRow(cells: [
                          DataCell(Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(s.name,
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600)),
                              if (provider.selectedAttendanceCircleId == 0)
                                Text(s.circleName,
                                    style: TextStyle(
                                        fontSize: 9.5,
                                        color: Colors.grey[600])),
                            ],
                          )),
                          DataCell(Text('$p',
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5))),
                          DataCell(Text('$ab',
                              style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5))),
                          DataCell(Text('$l',
                              style: const TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5))),
                          DataCell(Text('$rate%',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5))),
                        ]);
                      }).toList(),
                    ),
                  ],
                ),
              ),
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
                icon: const Icon(Icons.share, size: 15),
                label: const Text('تصدير التقرير'),
                onPressed: () {
                  _exportRangeCsv(
                    context,
                    currentStudents,
                    rangeRecords,
                    startDisplay,
                    endDisplay,
                    startStr,
                    endStr,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _exportRangeCsv(
    BuildContext context,
    List<StudentModel> students,
    List<AttendanceModel> records,
    String startDisplay,
    String endDisplay,
    String startStr,
    String endStr,
  ) async {
    final buffer = StringBuffer();
    buffer.write('\uFEFF');
    buffer.writeln(
        'تقرير تحضير فترة من $startDisplay إلى $endDisplay ($startStr إلى $endStr م)');
    buffer.writeln(
        'رقم القيد / الباركود,اسم الطالب,الحلقة,أيام الحضور,أيام الغياب,أيام التأخير,نسبة الالتزام (حضور وغياب فقط)');

    for (var s in students) {
      final sRecs = records.where((a) => a.studentId == s.id).toList();
      final p = sRecs.where((a) => a.status == 'حاضر').length;
      final ab = sRecs.where((a) => a.status == 'غائب').length;
      final l = sRecs.where((a) => a.status == 'متأخر').length;
      final relevantTotal = p + ab;
      final rate =
          relevantTotal > 0 ? ((p / relevantTotal) * 100).round() : 100;
      buffer.writeln(
        '"${s.studentCode}","${s.name}","${s.circleName}",$p,$ab,$l,"$rate%"',
      );
    }

    final bytes = utf8.encode(buffer.toString());
    await Share.shareXFiles(
      [
        XFile.fromData(
          bytes,
          name: 'attendance_range_${startStr}_to_$endStr.csv',
          mimeType: 'text/csv',
        ),
      ],
      text: 'تقرير تحضير فترة $startDisplay إلى $endDisplay',
    );
  }

  void _showMonthlyReportDialog(BuildContext context) {
    final provider = context.read<AppProvider>();
    final currentStudents = provider.selectedAttendanceCircleId == 0
        ? provider.students
        : provider.students
            .where((s) => s.circleId == provider.selectedAttendanceCircleId)
            .toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.calendar_month, color: Color(0xFF047857)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'التقرير الشهري التفصيلي للحضور والغياب',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: DataTable(
              columnSpacing: 10,
              columns: const [
                DataColumn(
                    label: Text('الطالب',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('حضور',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('غياب',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('تأخر',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('النسبة',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold))),
              ],
              rows: currentStudents.map((s) {
                final studentRecords = provider.attendance
                    .where((a) => a.studentId == s.id)
                    .toList();
                final p =
                    studentRecords.where((a) => a.status == 'حاضر').length;
                final ab =
                    studentRecords.where((a) => a.status == 'غائب').length;
                final l =
                    studentRecords.where((a) => a.status == 'متأخر').length;
                final relevantTotal = p + ab;
                final rate = relevantTotal > 0
                    ? ((p / relevantTotal) * 100).round()
                    : 100;

                return DataRow(cells: [
                  DataCell(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(s.name,
                          style: const TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.w600)),
                      if (provider.selectedAttendanceCircleId == 0)
                        Text(s.circleName,
                            style: TextStyle(
                                fontSize: 9.5, color: Colors.grey[600])),
                    ],
                  )),
                  DataCell(Text('$p',
                      style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5))),
                  DataCell(Text('$ab',
                      style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5))),
                  DataCell(Text('$l',
                      style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5))),
                  DataCell(Text('$rate%',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 11.5))),
                ]);
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportToExcel(
    BuildContext context,
    List<StudentModel> students,
    Map<int, AttendanceModel> attendanceMap,
    CircleModel circle,
  ) async {
    final provider = context.read<AppProvider>();
    final buffer = StringBuffer();

    // UTF-8 BOM so Excel opens Arabic correctly
    buffer.write('\uFEFF');
    buffer.writeln(
        'رقم القيد,اسم الطالب,الحلقة,الفترة,اليوم,التاريخ الهجري,التاريخ الميلادي,حالة التحضير,هاتف ولي الأمر,ملاحظات');

    for (var s in students) {
      final att = attendanceMap[s.id];
      final status = att?.status ?? 'غير مسجل';
      final notes = att?.notes ?? '';
      final cName = circle.id == 0 ? s.circleName : circle.name;
      buffer.writeln(
        '"${s.studentCode}","${s.name}","$cName","${provider.selectedSession}","${provider.currentDayName}","${provider.attendanceHijriDateString}","${provider.attendanceDateString}","$status","${s.guardianPhone}","$notes"',
      );
    }

    final bytes = utf8.encode(buffer.toString());
    final fileName =
        'attendance_${provider.selectedSession}_${provider.attendanceDateString}.csv';

    await Share.shareXFiles(
      [
        XFile.fromData(
          bytes,
          name: fileName,
          mimeType: 'text/csv',
        ),
      ],
      text: 'تقرير تحضير ${circle.name} - ${provider.selectedSession}',
    );
  }

  Future<void> _exportToPdf(
    BuildContext context,
    List<StudentModel> students,
    Map<int, AttendanceModel> attendanceMap,
    CircleModel circle,
  ) async {
    final provider = context.read<AppProvider>();
    final pdf = pw.Document();

    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context ctx) {
          final isAllCircles = circle.id == 0;
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    'حلقات القربات لتعليم القرآن الكريم',
                    style: pw.TextStyle(font: fontBold, fontSize: 18),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    'كشف تحضير الطلاب - حلقة: ${circle.name} (فترة ${provider.selectedSession})',
                    style: pw.TextStyle(font: fontBold, fontSize: 14),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    'اليوم: ${provider.currentDayName} | التاريخ الهجري: ${provider.attendanceHijriDateString} (${provider.attendanceDateString}م)',
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ),
                pw.Divider(thickness: 1.5),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  headers: [
                    'رقم القيد',
                    'اسم الطالب',
                    if (isAllCircles) 'الحلقة',
                    'الفترة',
                    'حالة التحضير',
                    'هاتف ولي الأمر',
                  ],
                  data: students.map((s) {
                    final att = attendanceMap[s.id];
                    return [
                      s.studentCode,
                      s.name,
                      if (isAllCircles) s.circleName,
                      provider.selectedSession,
                      att?.status ?? 'غير مسجل',
                      s.guardianPhone,
                    ];
                  }).toList(),
                  headerStyle: pw.TextStyle(font: fontBold, fontSize: 11),
                  cellStyle: const pw.TextStyle(fontSize: 10),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.grey200,
                  ),
                  cellAlignment: pw.Alignment.centerRight,
                  headerAlignment: pw.Alignment.centerRight,
                ),
                pw.Spacer(),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('معلم الحلقة: ${circle.teacherName}',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(
                        'تاريخ الطباعة: ${DateTime.now().toString().split(" ")[0]}',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('توقيع الإدارة: ........................',
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name:
          'attendance_${provider.selectedSession}_${provider.attendanceDateString}',
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'حاضر':
        return Colors.green[700]!;
      case 'متأخر':
        return Colors.amber[800]!;
      case 'غائب':
        return Colors.red[700]!;
      case 'معذور':
        return Colors.blue[700]!;
      default:
        return Colors.grey;
    }
  }
}
