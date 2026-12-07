import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:share_plus/share_plus.dart';
import '../app_provider.dart';
import '../models.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/student_code_widgets.dart';

class StudentsScreen extends StatelessWidget {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isAdmin = provider.isAdmin;
    final isParent = provider.isParent;
    final students = provider.students;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isParent ? 'بيانات ونتائج الطالب' : 'سجل بيانات الطلاب والدرجات',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF065F46),
        foregroundColor: Colors.white,
        actions: const [UserAppBarActions()],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showAddStudentDialog(context),
              backgroundColor: const Color(0xFF047857),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add),
              label: const Text('رفع بيانات طالب'),
            )
          : null,
      body: Column(
        children: [
          if (isParent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFFFEF3C7),
              child: const Row(
                children: [
                  Icon(Icons.family_restroom, color: Color(0xFFD97706), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'مرحباً بك ولي أمر الطالب. يتم هنا استعراض بيانات ونتائج وتقييمات الطالب المرتبط بحسابك.',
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

          Expanded(
            child: students.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isParent
                                ? Icons.person_search
                                : Icons.school_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isParent
                                ? 'لم يتم العثور على طالب مربوط بحسابك برقم القيد الحالي.\nيرجى التواصل مع إدارة الحلقات لربط حسابك برقم قيد الطالب.'
                                : 'لا يوجد طلاب مسجلون حالياً',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final studentGrades = provider.grades
                          .where((g) => g.studentId == student.id)
                          .toList();

                      final circle = provider.circles.firstWhere(
                        (c) => c.id == student.circleId,
                        orElse: () => CircleModel(
                          id: student.circleId,
                          name: student.circleName,
                          teacherName: '',
                          timing: '',
                          category: '',
                          location: '',
                          maxCapacity: 20,
                          description: '',
                        ),
                      );

                      final dScore = student.effectiveDawahScore;
                      final bScore = student.effectiveBehaviorScore;
                      final latestEval = student.latestEvaluation;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Row: Avatar + Name + Student Code Badge
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFFECFDF5),
                                    foregroundColor: const Color(0xFF047857),
                                    radius: 22,
                                    child: Text(
                                      student.name.isNotEmpty
                                          ? student.name[0]
                                          : 'ط',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          student.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFECFDF5),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                    color: const Color(0xFFA7F3D0)),
                                              ),
                                              child: Text(
                                                'قيد: ${student.studentCode}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF047857),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                student.circleName,
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[700]),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // ID Card QR Quick Button
                                  IconButton(
                                    icon: const Icon(Icons.qr_code,
                                        color: Color(0xFF047857), size: 22),
                                    tooltip: 'بطاقة قيد الطالب و QR',
                                    onPressed: () => showStudentIdCardDialog(
                                        context, student, circle),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Subtitle info
                              Text(
                                'المحفوظ: ${student.memorizedParts} أجزاء • هاتف ولي الأمر: ${student.guardianPhone}',
                                style: TextStyle(
                                    fontSize: 11.5, color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 10),

                              // Monthly Evaluation Bar (مقصد الدعوة ومقصد السلوك وسجل الفصل)
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    _showSemesterEvaluationsHistoryDialog(
                                        context, student),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.history_edu,
                                                  size: 13,
                                                  color: Color(0xFF047857)),
                                              const SizedBox(width: 4),
                                              Text(
                                                latestEval != null
                                                    ? 'آخر تقييم: ${latestEval.monthName}'
                                                    : 'سجل التقييمات الشهرية',
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              'الفصل: ${student.semesterRating} (${student.semesterOverallAverage})',
                                              style: const TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF92400E),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                const Icon(
                                                    Icons.campaign_rounded,
                                                    size: 15,
                                                    color: Color(0xFF047857)),
                                                const SizedBox(width: 4),
                                                const Text(
                                                  'مقصد الدعوة: ',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                Text(
                                                  '${dScore.toStringAsFixed(dScore.truncateToDouble() == dScore ? 0 : 1)}/10',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF047857),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                              width: 1,
                                              height: 14,
                                              color: Colors.grey[300]),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                const Icon(Icons.stars_rounded,
                                                    size: 15,
                                                    color: Color(0xFFD97706)),
                                                const SizedBox(width: 4),
                                                const Text(
                                                  'مقصد السلوك: ',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                Text(
                                                  '${bScore.toStringAsFixed(bScore.truncateToDouble() == bScore ? 0 : 1)}/10',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFFD97706),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Mobile Responsive Action Buttons
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                alignment: WrapAlignment.end,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  // Semester History Button
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF065F46),
                                      side: const BorderSide(
                                          color: Color(0xFFCBD5E1), width: 1),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () =>
                                        _showSemesterEvaluationsHistoryDialog(
                                            context, student),
                                    icon: const Icon(Icons.history_edu,
                                        size: 14),
                                    label: const Text('سجل الفصل',
                                        style: TextStyle(fontSize: 11)),
                                  ),

                                  // Monthly Evaluation Button (Edit / Add)
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF047857),
                                      side: const BorderSide(
                                          color: Color(0xFF047857), width: 1),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () =>
                                        _showMonthlyEvaluationDialog(
                                            context, student),
                                    icon: const Icon(Icons.star_rate, size: 14),
                                    label: const Text('التقييم الشهري',
                                        style: TextStyle(fontSize: 11)),
                                  ),

                                  if (isAdmin) ...[
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined,
                                          size: 19, color: Color(0xFF047857)),
                                      tooltip: 'تعديل بيانات الطالب',
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                      onPressed: () =>
                                          _showEditStudentDialog(context, student),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          size: 19, color: Colors.red),
                                      tooltip: 'حذف الطالب',
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                      onPressed: () =>
                                          _confirmDeleteStudent(context, student),
                                    ),
                                  ],

                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF047857),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () => _showStudentDetails(
                                        context, student, studentGrades, isAdmin, circle),
                                    icon: const Icon(Icons.assignment, size: 14),
                                    label: const Text('الدرجات والملف',
                                        style: TextStyle(fontSize: 11)),
                                  ),
                                ],
                              ),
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

  /// Dialog for Monthly Evaluation (مقصد الدعوة ومقصد السلوك لكل شهر مع إمكانية التعديل)
  void _showMonthlyEvaluationDialog(
    BuildContext context,
    StudentModel student, {
    String? initialMonthKey,
  }) {
    final provider = context.read<AppProvider>();
    final isAdmin = provider.isAdmin;

    // Build list of months (Covering current academic year 12 Hijri months + any evaluated months)
    HijriCalendar.setLocal('ar');
    final currentHijri = HijriCalendar.fromDate(provider.attendanceDate);

    final monthsList = <Map<String, String>>[];
    const arabicMonths = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الثاني',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];

    // Current year months
    final currentYear = currentHijri.hYear;
    for (int i = 0; i < 12; i++) {
      final m = i + 1;
      final key = '$currentYear-${m.toString().padLeft(2, '0')}';
      final label = '${arabicMonths[i]} $currentYearهـ';
      monthsList.add({'key': key, 'label': label});
    }

    // Previous year recent months (in case of overlap)
    for (int m = 10; m <= 12; m++) {
      final prevYear = currentYear - 1;
      final key = '$prevYear-${m.toString().padLeft(2, '0')}';
      final label = '${arabicMonths[m - 1]} $prevYearهـ';
      if (!monthsList.any((item) => item['key'] == key)) {
        monthsList.insert(0, {'key': key, 'label': label});
      }
    }

    // Add any student evaluation month if not in list
    for (var ev in student.monthlyEvaluations) {
      if (!monthsList.any((m) => m['key'] == ev.month)) {
        monthsList.add({'key': ev.month, 'label': ev.monthName});
      }
    }

    // Default selected month
    String selectedMonthKey = initialMonthKey ??
        '$currentYear-${currentHijri.hMonth.toString().padLeft(2, '0')}';
    if (!monthsList.any((m) => m['key'] == selectedMonthKey)) {
      selectedMonthKey = monthsList.first['key']!;
    }
    String selectedMonthName =
        monthsList.firstWhere((m) => m['key'] == selectedMonthKey)['label']!;

    // Find existing evaluation for selected month, or defaults
    final existing = student.getEvaluationForMonth(selectedMonthKey);
    double dawah = existing?.dawahScore ?? student.effectiveDawahScore;
    double behavior = existing?.behaviorScore ?? student.effectiveBehaviorScore;
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final isExisting =
              student.getEvaluationForMonth(selectedMonthKey) != null;

          void updateForMonth(String newKey, String newName) {
            final ev = student.getEvaluationForMonth(newKey);
            setState(() {
              selectedMonthKey = newKey;
              selectedMonthName = newName;
              dawah = ev?.dawahScore ?? student.effectiveDawahScore;
              behavior = ev?.behaviorScore ?? student.effectiveBehaviorScore;
              notesCtrl.text = ev?.notes ?? '';
            });
          }

          Widget buildQuickButtons({
            required double currentVal,
            required Color color,
            required Function(double) onSelected,
          }) {
            final presets = [10.0, 9.5, 9.0, 8.5, 8.0, 7.0];
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: presets.map((val) {
                  final isSelected = (currentVal - val).abs() < 0.05;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: ChoiceChip(
                      label: Text(
                        val == 10.0 ? '10' : val.toString(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: color,
                      backgroundColor: color.withValues(alpha: 0.1),
                      side: BorderSide(
                        color:
                            isSelected ? color : color.withValues(alpha: 0.3),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      visualDensity: VisualDensity.compact,
                      onSelected: isAdmin ? (_) => onSelected(val) : null,
                    ),
                  );
                }).toList(),
              ),
            );
          }

          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.star_rounded,
                      color: Color(0xFFD97706), size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isExisting
                            ? 'تعديل التقييم الشهري'
                            : 'رصد التقييم الشهري',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        student.name,
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey[700]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status banner indicating new or edit
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isExisting
                            ? const Color(0xFFFFFBEB)
                            : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isExisting
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFFA7F3D0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isExisting ? Icons.edit_note : Icons.add_task,
                            color: isExisting
                                ? const Color(0xFFD97706)
                                : const Color(0xFF047857),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isExisting
                                  ? 'تعديل تقييم مسجل مسبقاً لهذا الشهر'
                                  : 'رصد تقييم جديد لشهر $selectedMonthName',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: isExisting
                                    ? const Color(0xFFB45309)
                                    : const Color(0xFF065F46),
                              ),
                            ),
                          ),
                          if (isExisting && isAdmin)
                            InkWell(
                              onTap: () {
                                final ev = student
                                    .getEvaluationForMonth(selectedMonthKey);
                                if (ev != null) {
                                  _confirmDeleteEvaluation(
                                      context, student, ev);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.delete_outline,
                                        size: 14, color: Colors.red),
                                    SizedBox(width: 2),
                                    Text('حذف',
                                        style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Month Picker Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: selectedMonthKey,
                      decoration: const InputDecoration(
                        labelText: 'اختر شهر التقييم الهجري',
                        prefixIcon: Icon(Icons.calendar_month,
                            color: Color(0xFF047857), size: 20),
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                      ),
                      items: monthsList.map((m) {
                        final hasEval =
                            student.getEvaluationForMonth(m['key']!) != null;
                        return DropdownMenuItem(
                          value: m['key'],
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(m['label']!,
                                  style: const TextStyle(fontSize: 12.5)),
                              if (hasEval)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD1FAE5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('مرصود',
                                      style: TextStyle(
                                          fontSize: 9.5,
                                          color: Color(0xFF047857),
                                          fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final item =
                              monthsList.firstWhere((m) => m['key'] == val);
                          updateForMonth(item['key']!, item['label']!);
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Dawah Section
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.campaign_rounded,
                                      color: Color(0xFF047857), size: 18),
                                  SizedBox(width: 6),
                                  Text('مقصد الدعوة:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFA7F3D0)),
                                ),
                                child: Text(
                                  '${dawah.toStringAsFixed(1)} / 10',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF047857),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          buildQuickButtons(
                            currentVal: dawah,
                            color: const Color(0xFF047857),
                            onSelected: (val) =>
                                setState(() => dawah = val),
                          ),
                          Slider(
                            value: dawah,
                            min: 0,
                            max: 10,
                            divisions: 20,
                            activeColor: const Color(0xFF047857),
                            label: dawah.toStringAsFixed(1),
                            onChanged: isAdmin
                                ? (val) => setState(() => dawah = val)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Behavior Section
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.stars_rounded,
                                      color: Color(0xFFD97706), size: 18),
                                  SizedBox(width: 6),
                                  Text('مقصد السلوك:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFFDE68A)),
                                ),
                                child: Text(
                                  '${behavior.toStringAsFixed(1)} / 10',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD97706),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          buildQuickButtons(
                            currentVal: behavior,
                            color: const Color(0xFFD97706),
                            onSelected: (val) =>
                                setState(() => behavior = val),
                          ),
                          Slider(
                            value: behavior,
                            min: 0,
                            max: 10,
                            divisions: 20,
                            activeColor: const Color(0xFFD97706),
                            label: behavior.toStringAsFixed(1),
                            onChanged: isAdmin
                                ? (val) => setState(() => behavior = val)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (isAdmin)
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات التقييم للشهر (اختياري)',
                          hintText: 'اكتب أي ملاحظات تربوية أو سلوكية...',
                          prefixIcon: Icon(Icons.comment_outlined, size: 20),
                        ),
                      ),

                    const SizedBox(height: 14),

                    // Quick button to open full semester history
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      icon: const Icon(Icons.history_edu, size: 18),
                      label: Text(
                          'عرض سجل الفصل الدراسي بالكامل (${student.monthlyEvaluations.length} أشهر)'),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showSemesterEvaluationsHistoryDialog(
                            context, student);
                      },
                    ),

                    // List of already evaluated months with direct EDIT button
                    if (student.monthlyEvaluations.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'التقييمات المرصودة سابقاً (اضغط للتعديل):',
                            style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'المعدل: ${student.semesterOverallAverage}/10',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF047857)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...student.monthlyEvaluations.reversed.map((ev) {
                        final isSelected = ev.month == selectedMonthKey;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF0FDF4)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFE2E8F0),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ev.monthName,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? const Color(0xFF047857)
                                            : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Text(
                                            'دعوة: ${ev.dawahScore.toStringAsFixed(1)}',
                                            style: const TextStyle(
                                                fontSize: 10.5,
                                                color: Color(0xFF047857),
                                                fontWeight:
                                                    FontWeight.w600)),
                                        const Text(' • ',
                                            style: TextStyle(
                                                color: Colors.grey)),
                                        Text(
                                            'سلوك: ${ev.behaviorScore.toStringAsFixed(1)}',
                                            style: const TextStyle(
                                                fontSize: 10.5,
                                                color: Color(0xFFD97706),
                                                fontWeight:
                                                    FontWeight.w600)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (isAdmin)
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    foregroundColor: isSelected
                                        ? const Color(0xFF047857)
                                        : Colors.grey[700],
                                  ),
                                  icon: const Icon(Icons.edit, size: 14),
                                  label: Text(
                                      isSelected ? 'قيد التعديل' : 'تعديل',
                                      style:
                                          const TextStyle(fontSize: 11)),
                                  onPressed: isSelected
                                      ? null
                                      : () => updateForMonth(
                                          ev.month, ev.monthName),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
          actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              if (isAdmin)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isExisting
                        ? const Color(0xFFD97706)
                        : const Color(0xFF047857),
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(
                      isExisting ? Icons.save_as : Icons.check_circle,
                      size: 16),
                  label: Text(
                      isExisting ? 'حفظ تعديل التقييم' : 'رصد وحفظ التقييم'),
                  onPressed: () {
                    provider.setStudentMonthlyEvaluation(
                      studentId: student.id,
                      month: selectedMonthKey,
                      monthName: selectedMonthName,
                      dawahScore: dawah,
                      behaviorScore: behavior,
                      notes: notesCtrl.text.trim(),
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isExisting
                              ? 'تم تعديل تقييم شهر "$selectedMonthName" بنجاح'
                              : 'تم رصد وحفظ تقييم شهر "$selectedMonthName" بنجاح',
                        ),
                        backgroundColor: isExisting
                            ? const Color(0xFFD97706)
                            : const Color(0xFF047857),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  /// Dialog for viewing full semester evaluations history (سجل لجميع التقييمات خلال الفصل الدراسي)
  void _showSemesterEvaluationsHistoryDialog(
      BuildContext context, StudentModel student) {
    final provider = context.read<AppProvider>();
    final isAdmin = provider.isAdmin;
    final evaluations = student.monthlyEvaluations;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        actionsPadding: const EdgeInsets.all(12),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.history_edu,
                  color: Color(0xFF047857), size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'سجل التقييمات خلال الفصل الدراسي',
                    style:
                        TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${student.name} • قيد: ${student.studentCode}',
                    style: TextStyle(fontSize: 11.5, color: Colors.grey[700]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 6),
                // Semester Overview Card with Gradient
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF065F46), Color(0xFF047857)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFF047857).withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ملخص تقييمات الفصل الدراسي',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'التقدير: ${student.semesterRating}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSemesterStatItem(
                            'متوسط الدعوة',
                            '${student.semesterAverageDawah}/10',
                            Icons.campaign_rounded,
                            const Color(0xFFA7F3D0),
                          ),
                          Container(
                              width: 1, height: 32, color: Colors.white24),
                          _buildSemesterStatItem(
                            'متوسط السلوك',
                            '${student.semesterAverageBehavior}/10',
                            Icons.stars_rounded,
                            const Color(0xFFFDE68A),
                          ),
                          Container(
                              width: 1, height: 32, color: Colors.white24),
                          _buildSemesterStatItem(
                            'المعدل العام',
                            '${student.semesterOverallAverage}/10',
                            Icons.workspace_premium,
                            Colors.white,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Evaluation List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'أشهر الفصل المرصودة (${evaluations.length}):',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    if (isAdmin)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.add, size: 15),
                        label: const Text('رصد تقييم جديد',
                            style: TextStyle(fontSize: 11)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showMonthlyEvaluationDialog(context, student);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 6),

                if (evaluations.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.assignment_outlined,
                            size: 42, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        const Text(
                          'لم يتم رصد تقييمات شهرية لهذا الطالب حتى الآن',
                          style: TextStyle(fontSize: 12.5, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        if (isAdmin) ...[
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF047857),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                            ),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('رصد أول تقييم شهري للطالب'),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showMonthlyEvaluationDialog(context, student);
                            },
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ...evaluations.reversed.map((ev) {
                    final monthAvg = ((ev.dawahScore + ev.behaviorScore) / 2);
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_month,
                                        size: 15, color: Color(0xFF047857)),
                                    const SizedBox(width: 4),
                                    Text(
                                      ev.monthName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'معدل الشهر: ${monthAvg.toStringAsFixed(1)}/10',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF065F46)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Dawah Bar
                            _buildScoreProgressBar(
                              label: 'مقصد الدعوة',
                              score: ev.dawahScore,
                              color: const Color(0xFF047857),
                              icon: Icons.campaign_rounded,
                            ),
                            const SizedBox(height: 6),
                            // Behavior Bar
                            _buildScoreProgressBar(
                              label: 'مقصد السلوك',
                              score: ev.behaviorScore,
                              color: const Color(0xFFD97706),
                              icon: Icons.stars_rounded,
                            ),
                            if (ev.notes.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.comment_outlined,
                                        size: 13, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        ev.notes,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[800]),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (ev.evaluatedAt.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'تاريخ الرصد: ${ev.evaluatedAt}',
                                  style: TextStyle(
                                      fontSize: 9.5, color: Colors.grey[500]),
                                ),
                              ),
                            if (isAdmin) ...[
                              const Divider(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: Colors.red),
                                    tooltip: 'حذف تقييم هذا الشهر',
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(6),
                                    onPressed: () =>
                                        _confirmDeleteEvaluation(
                                            context, student, ev),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(Icons.edit, size: 13),
                                    label: const Text('تعديل التقييم',
                                        style: TextStyle(fontSize: 11)),
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _showMonthlyEvaluationDialog(
                                          context, student,
                                          initialMonthKey: ev.month);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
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
          if (evaluations.isNotEmpty)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.share, size: 15),
              label: const Text('مشاركة التقرير'),
              onPressed: () => _shareSemesterReport(context, student),
            ),
        ],
      ),
    );
  }

  void _confirmDeleteEvaluation(
    BuildContext context,
    StudentModel student,
    MonthlyEvaluation ev,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف التقييم'),
        content: Text(
            'هل أنت متأكد من حذف تقييم شهر "${ev.monthName}" للطالب "${student.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              context
                  .read<AppProvider>()
                  .deleteStudentMonthlyEvaluation(student.id, ev.month);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم حذف تقييم شهر ${ev.monthName}'),
                  backgroundColor: Colors.red[700],
                ),
              );
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Widget _buildSemesterStatItem(
      String label, String value, IconData icon, Color textColor) {
    return Column(
      children: [
        Icon(icon, size: 16, color: textColor),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 9.5)),
      ],
    );
  }

  Widget _buildScoreProgressBar({
    required String label,
    required double score,
    required Color color,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        SizedBox(
          width: 75,
          child: Text(label,
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (score / 10).clamp(0.0, 1.0),
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${score.toStringAsFixed(1)}/10',
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Future<void> _shareSemesterReport(
      BuildContext context, StudentModel student) async {
    final buffer = StringBuffer();
    buffer.writeln('حلقات القربات لتعليم القرآن الكريم والتعليم الشرعي');
    buffer.writeln('------------------------------------------');
    buffer.writeln('تقرير تقييمات الفصل الدراسي للطالب: ${student.name}');
    buffer.writeln(
        'رقم القيد: ${student.studentCode} | الحلقة: ${student.circleName}');
    buffer.writeln(
        'التقدير العام للفصل: ${student.semesterRating} (${student.semesterOverallAverage}/10)');
    buffer.writeln('متوسط مقصد الدعوة: ${student.semesterAverageDawah}/10');
    buffer.writeln('متوسط مقصد السلوك: ${student.semesterAverageBehavior}/10');
    buffer.writeln('------------------------------------------');
    buffer.writeln('سجل التقييمات الشهرية:');
    for (var ev in student.monthlyEvaluations) {
      buffer.writeln(
          '• شهر ${ev.monthName}: دعوة ${ev.dawahScore.toStringAsFixed(1)}/10 | سلوك ${ev.behaviorScore.toStringAsFixed(1)}/10');
      if (ev.notes.isNotEmpty) {
        buffer.writeln('  ملاحظات: ${ev.notes}');
      }
    }
    buffer.writeln('------------------------------------------');
    buffer.writeln('مع تحيات إدارة ومشرفي حلقات القربات');

    await Share.share(
      buffer.toString(),
      subject: 'تقرير تقييمات الطالب ${student.name}',
    );
  }

  void _showStudentDetails(
    BuildContext context,
    StudentModel student,
    List<GradeModel> grades,
    bool isAdmin,
    CircleModel circle,
  ) {
    final provider = context.read<AppProvider>();
    final studentAttendances =
        provider.attendance.where((a) => a.studentId == student.id).toList();

    final presentCount =
        studentAttendances.where((a) => a.status == 'حاضر').length;
    final absentCount =
        studentAttendances.where((a) => a.status == 'غائب').length;
    final lateCount =
        studentAttendances.where((a) => a.status == 'متأخر').length;
    final totalDays = studentAttendances.length;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.9,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    student.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.qr_code, color: Color(0xFF047857)),
                  tooltip: 'عرض وطباعة بطاقة القيد و QR',
                  onPressed: () =>
                      showStudentIdCardDialog(context, student, circle),
                ),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            Text(
              'رقم القيد: ${student.studentCode} | الحلقة: ${student.circleName}',
              style: TextStyle(color: Colors.grey[700], fontSize: 12),
            ),
            const Divider(),

            // Monthly Evaluation Box with Semester Summary & History
            Card(
              color: const Color(0xFFF8FAFC),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.history_edu,
                                size: 16, color: Color(0xFF047857)),
                            const SizedBox(width: 4),
                            Text(
                              student.latestEvaluation != null
                                  ? 'آخر تقييم: ${student.latestEvaluation!.monthName}'
                                  : 'التقييم الشهري ومقاصد التربية',
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF065F46)),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'معدل الفصل: ${student.semesterRating} (${student.semesterOverallAverage})',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.campaign_rounded,
                                      size: 14, color: Color(0xFF047857)),
                                  SizedBox(width: 4),
                                  Text('مقصد الدعوة',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${student.effectiveDawahScore.toStringAsFixed(1)} / 10',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF047857)),
                              ),
                              Text(
                                'متوسط الفصل: ${student.semesterAverageDawah}',
                                style: TextStyle(
                                    fontSize: 9.5, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        Container(
                            width: 1, height: 42, color: Colors.grey[300]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.stars_rounded,
                                      size: 14, color: Color(0xFFD97706)),
                                  SizedBox(width: 4),
                                  Text('مقصد السلوك',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${student.effectiveBehaviorScore.toStringAsFixed(1)} / 10',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD97706)),
                              ),
                              Text(
                                'متوسط الفصل: ${student.semesterAverageBehavior}',
                                style: TextStyle(
                                    fontSize: 9.5, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                            ),
                            icon: const Icon(Icons.history_edu, size: 14),
                            label: Text(
                              'سجل الفصل (${student.monthlyEvaluations.length})',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showSemesterEvaluationsHistoryDialog(
                                  context, student);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF047857),
                              foregroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                            ),
                            icon: const Icon(Icons.star_rate, size: 14),
                            label: const Text('تقييم / تعديل شهري',
                                style: TextStyle(fontSize: 11)),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showMonthlyEvaluationDialog(context, student);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Attendance Summary Box
            Card(
              elevation: 0,
              color: Colors.grey[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('الحضور', presentCount.toString(), Colors.green[700]!),
                    _buildStatItem('الغياب', absentCount.toString(), Colors.red[700]!),
                    _buildStatItem('التأخير', lateCount.toString(), Colors.amber[800]!),
                    _buildStatItem('إجمالي الأيام', totalDays.toString(), Colors.blue[700]!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('سجل الدرجات والاختبارات:',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                if (isAdmin)
                  ElevatedButton.icon(
                    onPressed: () => _showAddGradeDialog(ctx, student.id),
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('رصد درجة', style: TextStyle(fontSize: 11)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF047857),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),

            Expanded(
              child: grades.isEmpty
                  ? const Center(child: Text('لا توجد درجات مرصودة حتى الآن'))
                  : ListView.builder(
                      itemCount: grades.length,
                      itemBuilder: (context, index) {
                        final g = grades[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            title: Text(g.testTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text(
                                'النوع: ${g.category} | التاريخ: ${g.date}\nملاحظات: ${g.notes}',
                                style: const TextStyle(fontSize: 11)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${g.score} / ${g.maxScore}',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green),
                                ),
                                if (isAdmin) ...[
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 17, color: Color(0xFF047857)),
                                    tooltip: 'تعديل الدرجة',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () =>
                                        _showEditGradeDialog(ctx, g),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 17, color: Colors.red),
                                    tooltip: 'حذف الدرجة',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () =>
                                        _confirmDeleteGrade(ctx, g),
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
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10.5, color: Colors.grey[700])),
      ],
    );
  }

  void _showAddGradeDialog(BuildContext context, int studentId) {
    final titleCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'تسميع دوري');
    final scoreCtrl = TextEditingController(text: '95');
    final maxCtrl = TextEditingController(text: '100');
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('رصد درجة جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                    labelText: 'عنوان الاختبار / التسميع')),
            TextField(
                controller: catCtrl,
                decoration: const InputDecoration(labelText: 'نوع التقييم')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                      controller: scoreCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'الدرجة')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                      controller: maxCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'الدرجة القصوى')),
                ),
              ],
            ),
            TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظة المعلم')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white),
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                ctx.read<AppProvider>().addGrade(GradeModel(
                      id: DateTime.now().millisecondsSinceEpoch,
                      studentId: studentId,
                      testTitle: titleCtrl.text,
                      category: catCtrl.text,
                      score: double.tryParse(scoreCtrl.text) ?? 95,
                      maxScore: double.tryParse(maxCtrl.text) ?? 100,
                      date: DateTime.now().toString().split(' ')[0],
                      notes: notesCtrl.text,
                    ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showEditGradeDialog(BuildContext context, GradeModel grade) {
    final titleCtrl = TextEditingController(text: grade.testTitle);
    final catCtrl = TextEditingController(text: grade.category);
    final scoreCtrl = TextEditingController(text: grade.score.toString());
    final maxCtrl = TextEditingController(text: grade.maxScore.toString());
    final notesCtrl = TextEditingController(text: grade.notes);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.edit, color: Color(0xFF047857)),
            SizedBox(width: 8),
            Text('تعديل الدرجة'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                    labelText: 'عنوان الاختبار / التسميع')),
            TextField(
                controller: catCtrl,
                decoration: const InputDecoration(labelText: 'نوع التقييم')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                      controller: scoreCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'الدرجة')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                      controller: maxCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'الدرجة القصوى')),
                ),
              ],
            ),
            TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظة المعلم')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white),
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                ctx.read<AppProvider>().updateGrade(grade.copyWith(
                      testTitle: titleCtrl.text,
                      category: catCtrl.text,
                      score: double.tryParse(scoreCtrl.text) ?? grade.score,
                      maxScore:
                          double.tryParse(maxCtrl.text) ?? grade.maxScore,
                      notes: notesCtrl.text,
                    ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteGrade(BuildContext context, GradeModel grade) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red),
            SizedBox(width: 8),
            Text('حذف الدرجة'),
          ],
        ),
        content: Text('هل أنت متأكد من حذف درجة "${grade.testTitle}"؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white),
            onPressed: () {
              ctx.read<AppProvider>().deleteGrade(grade.id);
              Navigator.pop(ctx);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showAddStudentDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final studentCodeCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final ageCtrl = TextEditingController(text: '14');
    final levelCtrl = TextEditingController(text: 'المرحلة المتوسطة');
    final partsCtrl = TextEditingController(text: '3');
    final circles = context.read<AppProvider>().circles;
    int selectedCircleId = circles.isNotEmpty ? circles.first.id : 1;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.person_add_alt_1, color: Color(0xFF047857)),
              SizedBox(width: 8),
              Text('إضافة طالب جديد'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الطالب الرباعي *',
                    hintText: 'مثال: محمد عبدالله أحمد',
                    prefixIcon: Icon(Icons.person, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: studentCodeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رمز الباركود / QR كود (يدوي من المدير) *',
                    hintText: 'اكتب رقم الباركود للطالب أو امسحه بالماسح',
                    helperText: 'المدير يحدد الباركود لكل طالب لربطه ببطاقته وتحضيره',
                    prefixIcon: Icon(Icons.qr_code_2, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'هاتف ولي الأمر *',
                    hintText: 'مثال: 966500000000',
                    prefixIcon: Icon(Icons.phone, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'العمر',
                    prefixIcon: Icon(Icons.cake, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: levelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'المستوى الدراسي',
                    prefixIcon: Icon(Icons.school, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: partsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'الأجزاء المحفوظة',
                    prefixIcon: Icon(Icons.menu_book, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: selectedCircleId,
                  decoration: const InputDecoration(
                    labelText: 'الحلقة',
                    prefixIcon: Icon(Icons.group_work, color: Color(0xFF047857)),
                  ),
                  items: circles
                      .map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedCircleId = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final code = studentCodeCtrl.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال اسم الطالب')),
                  );
                  return;
                }
                if (code.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال رمز الباركود / QR كود يدوياً')),
                  );
                  return;
                }
                final circle = circles.firstWhere(
                  (c) => c.id == selectedCircleId,
                  orElse: () => circles.first,
                );
                ctx.read<AppProvider>().addStudent(StudentModel(
                      id: DateTime.now().millisecondsSinceEpoch,
                      name: name,
                      studentCode: code,
                      circleId: circle.id,
                      circleName: circle.name,
                      age: int.tryParse(ageCtrl.text) ?? 14,
                      educationalLevel: levelCtrl.text,
                      guardianPhone: phoneCtrl.text,
                      enrollmentDate:
                          DateTime.now().toString().split(' ')[0],
                      memorizedParts: int.tryParse(partsCtrl.text) ?? 0,
                    ));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تمت إضافة الطالب [$name] برمز باركود [$code] بنجاح')),
                );
              },
              child: const Text('حفظ الطالب'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditStudentDialog(BuildContext context, StudentModel student) {
    final nameCtrl = TextEditingController(text: student.name);
    final codeCtrl = TextEditingController(text: student.studentCode);
    final phoneCtrl = TextEditingController(text: student.guardianPhone);
    final studentPhoneCtrl = TextEditingController(text: student.studentPhone);
    final ageCtrl = TextEditingController(text: student.age.toString());
    final levelCtrl = TextEditingController(text: student.educationalLevel);
    final partsCtrl =
        TextEditingController(text: student.memorizedParts.toString());
    final notesCtrl = TextEditingController(text: student.notes);
    final circles = context.read<AppProvider>().circles;
    int selectedCircleId = student.circleId;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.edit, color: Color(0xFF047857)),
              SizedBox(width: 8),
              Text('تعديل بيانات الطالب'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الطالب الرباعي *',
                    prefixIcon: Icon(Icons.person, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رمز الباركود / QR كود (يدوي من المدير) *',
                    hintText: 'أدخل أو عدّل رمز الباركود المخصص للطالب',
                    helperText: 'يُستخدم هذا الكود للتحضير بالمسح الضوئي و QR',
                    prefixIcon: Icon(Icons.qr_code_2, color: Color(0xFF047857)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'هاتف ولي الأمر *',
                    prefixIcon: Icon(Icons.phone, color: Color(0xFF047857)),
                  ),
                ),
                TextField(
                    controller: studentPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'هاتف الطالب (اختياري)')),
                TextField(
                    controller: ageCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'العمر')),
                TextField(
                    controller: levelCtrl,
                    decoration:
                        const InputDecoration(labelText: 'المستوى الدراسي')),
                TextField(
                    controller: partsCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'الأجزاء المحفوظة')),
                TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'ملاحظات')),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: circles.any((c) => c.id == selectedCircleId)
                      ? selectedCircleId
                      : (circles.isNotEmpty ? circles.first.id : null),
                  decoration: const InputDecoration(labelText: 'الحلقة'),
                  items: circles
                      .map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedCircleId = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF047857),
                  foregroundColor: Colors.white),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final code = codeCtrl.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال اسم الطالب')),
                  );
                  return;
                }
                if (code.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال رمز الباركود / QR كود يدوياً')),
                  );
                  return;
                }
                final circle = circles.firstWhere(
                    (c) => c.id == selectedCircleId,
                    orElse: () => circles.first);
                ctx.read<AppProvider>().updateStudent(student.copyWith(
                      name: name,
                      studentCode: code,
                      guardianPhone: phoneCtrl.text,
                      studentPhone: studentPhoneCtrl.text,
                      age: int.tryParse(ageCtrl.text) ?? student.age,
                      educationalLevel: levelCtrl.text,
                      memorizedParts:
                          int.tryParse(partsCtrl.text) ?? student.memorizedParts,
                      notes: notesCtrl.text,
                      circleId: circle.id,
                      circleName: circle.name,
                    ));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم تحديث بيانات الطالب [$name] ورمز الباركود [$code] بنجاح')),
                );
              },
              child: const Text('تحديث'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteStudent(BuildContext context, StudentModel student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('حذف الطالب'),
          ],
        ),
        content: Text(
            'هل أنت متأكد من حذف الطالب "${student.name}"؟ سيتم حذف جميع درجاته وسجلات حضوره المرتبطة به نهائياً.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white),
            onPressed: () {
              ctx.read<AppProvider>().deleteStudent(student.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم حذف الطالب "${student.name}" بنجاح'),
                  backgroundColor: Colors.red[700],
                ),
              );
            },
            child: const Text('تأكيد الحذف'),
          ),
        ],
      ),
    );
  }
}
