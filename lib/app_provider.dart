import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import 'models.dart';
import 'services/storage_service.dart';

class AppProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;
  bool get isCloudMode => _storage.isCloudEnabled;
  String? _startupError;
  String? get startupError => _startupError;
  String? _operationError;
  String? get operationError => _operationError;

  AppProvider() {
    _initStorage();
  }

  Future<void> _initStorage() async {
    if (_storage.isCloudEnabled) {
      try {
        _currentUser = await _storage.restoreCloudSession();
        if (_currentUser != null) {
          await _loadCloudState();
        }
      } catch (error) {
        _startupError = error.toString();
        _currentUser = null;
      }
      _isInitialized = true;
      notifyListeners();
      return;
    }

    final savedUsers = await _storage.loadUsers();
    if (savedUsers != null && savedUsers.isNotEmpty) {
      _users.clear();
      _users.addAll(savedUsers);
    } else {
      await _storage.saveUsers(_users);
    }

    final savedCircles = await _storage.loadCircles();
    if (savedCircles != null) {
      _circles.clear();
      _circles.addAll(savedCircles);
      if (_circles.isNotEmpty) {
        _selectedAttendanceCircleId = 0; // جميع الحلقات معاً افتراضياً
      }
    } else {
      await _storage.saveCircles(_circles);
    }

    final savedCurricula = await _storage.loadCurricula();
    if (savedCurricula != null) {
      _curricula.clear();
      _curricula.addAll(savedCurricula);
    } else {
      await _storage.saveCurricula(_curricula);
    }

    final savedPlans = await _storage.loadStudyPlans();
    if (savedPlans != null) {
      _studyPlans.clear();
      _studyPlans.addAll(savedPlans);
    } else {
      await _storage.saveStudyPlans(_studyPlans);
    }

    final savedStudents = await _storage.loadStudents();
    if (savedStudents != null) {
      _students.clear();
      _students.addAll(savedStudents);
    } else {
      await _storage.saveStudents(_students);
    }

    final savedAttendance = await _storage.loadAttendance();
    if (savedAttendance != null) {
      _attendance.clear();
      _attendance.addAll(savedAttendance);
    } else {
      await _storage.saveAttendance(_attendance);
    }

    final savedGrades = await _storage.loadGrades();
    if (savedGrades != null) {
      _grades.clear();
      _grades.addAll(savedGrades);
    } else {
      await _storage.saveGrades(_grades);
    }

    final savedUserId = await _storage.loadCurrentUserId();
    if (savedUserId != null && _currentUser == null) {
      final foundUser = _users.firstWhere(
        (u) => u.id == savedUserId && u.isActive,
        orElse: () => UserModel(
          id: '',
          username: '',
          password: '',
          displayName: '',
          role: UserRole.user,
        ),
      );
      if (foundUser.id.isNotEmpty) {
        _currentUser = foundUser;
      }
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _loadCloudState() async {
    final currentUser = _currentUser;
    if (currentUser == null) return;

    _users
      ..clear()
      ..addAll(currentUser.role == UserRole.admin
          ? (await _storage.loadUsers() ?? [currentUser])
          : [currentUser]);

    final savedCircles = await _storage.loadCircles();
    if (savedCircles != null) {
      _circles
        ..clear()
        ..addAll(savedCircles);
      if (_circles.isNotEmpty) {
        _selectedAttendanceCircleId = 0; // جميع الحلقات معاً افتراضياً
      }
    }
    final savedCurricula = await _storage.loadCurricula();
    if (savedCurricula != null) {
      _curricula
        ..clear()
        ..addAll(savedCurricula);
    }
    final savedPlans = await _storage.loadStudyPlans();
    if (savedPlans != null) {
      _studyPlans
        ..clear()
        ..addAll(savedPlans);
    }
    final savedStudents = await _storage.loadStudents();
    if (savedStudents != null) {
      _students
        ..clear()
        ..addAll(savedStudents);
    }
    final savedAttendance = await _storage.loadAttendance();
    if (savedAttendance != null) {
      _attendance
        ..clear()
        ..addAll(savedAttendance);
    }
    final savedGrades = await _storage.loadGrades();
    if (savedGrades != null) {
      _grades
        ..clear()
        ..addAll(savedGrades);
    }
  }

  Future<void> _persist(Future<void> operation) async {
    try {
      await operation;
      _operationError = null;
    } on StorageException catch (error) {
      _operationError = error.message;
    } catch (error) {
      _operationError = 'تعذر حفظ البيانات: $error';
    }
    notifyListeners();
  }

  Future<void> _persistAll(List<Future<void>> operations) async {
    try {
      await Future.wait(operations);
      _operationError = null;
    } on StorageException catch (error) {
      _operationError = error.message;
    } catch (error) {
      _operationError = 'تعذر حفظ البيانات: $error';
    }
    notifyListeners();
  }

  String? takeOperationError() {
    final error = _operationError;
    _operationError = null;
    return error;
  }

  int _currentTab = 0;
  int get currentTab => _currentTab;

  void setTab(int index) {
    _currentTab = index;
    notifyListeners();
  }

  final List<UserModel> _users = [
    UserModel(
      id: '1',
      username: 'admin',
      password: 'admin123',
      displayName: 'مدير النظام',
      role: UserRole.admin,
      phone: '0501112233',
      createdAt: '2026-01-01',
    ),
    UserModel(
      id: '2',
      username: 'user',
      password: 'user123',
      displayName: 'مستخدم تجريبي (قراءة فقط)',
      role: UserRole.user,
      phone: '0504445566',
      createdAt: '2026-02-15',
    ),
  ];
  List<UserModel> get users => List.unmodifiable(_users);

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isParent => _currentUser?.role == UserRole.parent;

  String? _loginError;
  String? get loginError => _loginError;

  Future<bool> login(String username, String password) async {
    _loginError = null;
    final trimmedUser = username.trim().toLowerCase();
    final trimmedPass = password.trim();

    if (_storage.isCloudEnabled) {
      try {
        _currentUser = await _storage.loginCloud(trimmedUser, trimmedPass);
        await _loadCloudState();
        _currentTab = isParent ? 4 : 0;
        notifyListeners();
        return true;
      } on StorageException catch (error) {
        _currentUser = null;
        _loginError = error.message;
        notifyListeners();
        return false;
      } catch (error) {
        _currentUser = null;
        _loginError = 'تعذر الاتصال بالخادم: $error';
        notifyListeners();
        return false;
      }
    }

    final found = _users.firstWhere(
      (u) =>
          u.username.toLowerCase() == trimmedUser && u.password == trimmedPass,
      orElse: () => UserModel(
        id: '',
        username: '',
        password: '',
        displayName: '',
        role: UserRole.user,
      ),
    );

    if (found.id.isNotEmpty) {
      if (!found.isActive) {
        _loginError = 'هذا الحساب معطل حالياً. يرجى مراجعة إدارة الحلقات.';
        notifyListeners();
        return false;
      }
      _currentUser = found;
      _currentTab = isParent ? 4 : 0;
      await _storage.saveCurrentUserId(_currentUser?.id);
      notifyListeners();
      return true;
    } else {
      _loginError = 'اسم المستخدم أو كلمة المرور غير صحيحة';
      notifyListeners();
      return false;
    }
  }

  void loginAsRole(UserRole role) {
    if (_storage.isCloudEnabled) {
      _loginError = 'الدخول السريع غير متاح على الحسابات السحابية';
      notifyListeners();
      return;
    }
    _loginError = null;
    final user = _users.firstWhere(
      (u) => u.role == role,
      orElse: () => _users.first,
    );
    _currentUser = user;
    _storage.saveCurrentUserId(_currentUser?.id);
    notifyListeners();
  }

  Future<String?> registerUser({
    required String username,
    required String password,
    required String displayName,
    String phone = '',
  }) async {
    final trimmedUser = username.trim().toLowerCase();
    if (trimmedUser.length < 3) {
      return 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
    }
    if (password.trim().length < 9) {
      return 'كلمة المرور يجب أن تكون 9 خانات على الأقل';
    }
    if (displayName.trim().isEmpty) {
      return 'يرجى كتابة الاسم الكامل';
    }

    if (_storage.isCloudEnabled) {
      try {
        _currentUser = await _storage.registerCloud(
          username: trimmedUser,
          password: password.trim(),
          displayName: displayName.trim(),
          phone: phone.trim(),
        );
        _loginError = null;
        await _loadCloudState();
        notifyListeners();
        return null;
      } on StorageException catch (error) {
        _loginError = error.message;
        notifyListeners();
        return error.message;
      } catch (error) {
        _loginError = 'تعذر الاتصال بالخادم: ';
        notifyListeners();
        return 'تعذر الاتصال بالخادم: ';
      }
    }

    final exists = _users.any((u) => u.username.toLowerCase() == trimmedUser);
    if (exists) {
      return 'اسم المستخدم هذا مستخدم بالفعل، يرجى اختيار اسم آخر';
    }

    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: trimmedUser,
      password: password.trim(),
      displayName: displayName.trim(),
      role: UserRole.user,
      phone: phone.trim(),
      createdAt: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    _users.add(newUser);
    _currentUser = newUser;
    _loginError = null;
    _persist(_storage.saveUsers(_users));
    await _storage.saveCurrentUserId(_currentUser?.id);
    notifyListeners();
    return null;
  }

  Future<void> adminCreateUser(UserModel user) async {
    if (!isAdmin) return;
    _users.add(user);
    notifyListeners();
    try {
      await _storage.saveUsers(_users);
    } catch (e) {
      _users.removeWhere((u) => u.id == user.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateUser(UserModel user) async {
    if (!isAdmin) return;
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      final oldUser = _users[index];
      _users[index] = user;
      if (_currentUser?.id == user.id) {
        _currentUser = user;
      }
      notifyListeners();
      try {
        await _storage.saveUsers(_users);
      } catch (e) {
        _users[index] = oldUser;
        if (_currentUser?.id == user.id) {
          _currentUser = oldUser;
        }
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> toggleUserRole(String userId) async {
    if (!isAdmin) return;
    final index = _users.indexWhere((u) => u.id == userId);
    if (index >= 0) {
      final old = _users[index];
      final newRole =
          old.role == UserRole.admin ? UserRole.user : UserRole.admin;
      _users[index] = old.copyWith(role: newRole);
      if (_currentUser?.id == userId) {
        _currentUser = _users[index];
      }
      notifyListeners();
      try {
        await _storage.saveUsers(_users);
      } catch (e) {
        _users[index] = old;
        if (_currentUser?.id == userId) {
          _currentUser = old;
        }
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> toggleUserStatus(String userId) async {
    if (!isAdmin) return;
    final index = _users.indexWhere((u) => u.id == userId);
    if (index >= 0) {
      final old = _users[index];
      _users[index] = old.copyWith(isActive: !old.isActive);
      notifyListeners();
      try {
        await _storage.saveUsers(_users);
      } catch (e) {
        _users[index] = old;
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> deleteUser(String userId) async {
    if (!isAdmin) return;
    if (_currentUser?.id == userId) return;
    final index = _users.indexWhere((u) => u.id == userId);
    if (index >= 0) {
      final removed = _users[index];
      _users.removeAt(index);
      notifyListeners();
      try {
        await _storage.saveUsers(_users);
      } catch (e) {
        _users.insert(index, removed);
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> logout() async {
    if (_storage.isCloudEnabled) {
      try {
        await _storage.logoutCloud();
      } catch (error) {
        _operationError = 'تعذر إغلاق الجلسة على الخادم: $error';
        notifyListeners();
        return;
      }
    }
    _currentUser = null;
    _currentTab = 0;
    _loginError = null;
    if (!_storage.isCloudEnabled) {
      await _storage.saveCurrentUserId(null);
    }
    notifyListeners();
  }

  final List<CircleModel> _circles = [
    CircleModel(
      id: 1,
      name: "حلقة الصديق",
      teacherName: "الأستاذ عبدالله",
      timing: "بعد صلاة المغرب",
      category: "",
      location: "المصلى",
      maxCapacity: 15,
      description: "",
    ),
    CircleModel(
      id: 2,
      name: "حلقة الفاروق",
      teacherName: "الأستاذ محمد",
      timing: "بعد صلاة المغرب",
      category: "",
      location: "المصلى",
      maxCapacity: 18,
      description: "",
    ),
    CircleModel(
      id: 3,
      name: "حلقة أبي الحسنين",
      teacherName: "الأستاذ عبدالله",
      timing: "بعد صلاة المغرب",
      category: "",
      location: "المصلى",
      maxCapacity: 20,
      description: "",
    ),
  ];
  List<CircleModel> get circles => _circles;

  final List<CurriculumModel> _curricula = [
    CurriculumModel(
      id: 1,
      title: "سفينة النجاة",
      category: "فقه",
      author: "",
      totalLessons: 18,
      targetLevel: "",
      summary: "",
      keyTopics: "",
    ),
    CurriculumModel(
      id: 2,
      title: "الأربعون النووية",
      category: "حديث شريف",
      author: "الإمام يحيى بن شرف النووي",
      totalLessons: 24,
      targetLevel: "",
      summary: "",
      keyTopics: "",
    ),
  ];
  List<CurriculumModel> get curricula => _curricula;

  final List<StudyPlanModel> _studyPlans = [
    StudyPlanModel(
      id: 1,
      title: "خطة إتمام حفظ جزء عم وتبارك",
      circleCategory: "",
      durationWeeks: 16,
      weeklyMemorization: "",
      weeklyRevision: "",
      educationalFocus: "",
      status: "نشطة",
    ),
  ];
  List<StudyPlanModel> get studyPlans => _studyPlans;

  final List<StudentModel> _students = [
    StudentModel(
      id: 1,
      name: "عبد الله بن محمد",
      studentCode: "STD-201",
      circleId: 1,
      circleName: "حلقة الصديق",
      age: 15,
      educationalLevel: "المرحلة المتوسطة",
      guardianPhone: "0501234567",
      studentPhone: "0559876543",
      enrollmentDate: "2025-09-01",
      memorizedParts: 12,
      notes: "",
    ),
    StudentModel(
      id: 2,
      name: "عمر بن علي",
      studentCode: "STD-202",
      circleId: 2,
      circleName: "حلقة الفاروق",
      age: 16,
      educationalLevel: "",
      guardianPhone: "0531122334",
      enrollmentDate: "2025-09-05",
      memorizedParts: 9,
      notes: "",
    ),
    StudentModel(
      id: 3,
      name: "طالب تجريبي",
      studentCode: "STD-301",
      circleId: 3,
      circleName: "حلقة أبي الحسنين",
      age: 11,
      educationalLevel: "المرحلة الابتدائية",
      guardianPhone: "0544556677",
      enrollmentDate: "2025-09-10",
      memorizedParts: 4,
      notes: "",
    ),
  ];
  List<StudentModel> get students {
    if (isParent) {
      final rawCodes = _currentUser?.studentCode ?? '';
      final codes = rawCodes
          .split(',')
          .map((c) => c.trim().toLowerCase())
          .where((c) => c.isNotEmpty)
          .toSet();
      if (codes.isEmpty) return const [];
      return _students
          .where((s) => codes.contains(s.studentCode.trim().toLowerCase()))
          .toList();
    }
    return _students;
  }

  List<StudentModel> get allStudents => _students;

  final List<AttendanceModel> _attendance = [];
  List<AttendanceModel> get attendance => _attendance;
  int _selectedAttendanceCircleId = 0;
  int get selectedAttendanceCircleId => _selectedAttendanceCircleId;

  DateTime _attendanceDate = DateTime.now();
  DateTime get attendanceDate => _attendanceDate;

  String _selectedSession = 'المغرب';
  String get selectedSession => _selectedSession;

  void setSelectedSession(String session) {
    _selectedSession = session;
    notifyListeners();
  }

  static const Map<int, String> arabicDayNames = {
    DateTime.saturday: 'السبت',
    DateTime.sunday: 'الأحد',
    DateTime.monday: 'الاثنين',
    DateTime.tuesday: 'الثلاثاء',
    DateTime.wednesday: 'الأربعاء',
    DateTime.thursday: 'الخميس',
    DateTime.friday: 'الجمعة',
  };

  String get currentDayName => arabicDayNames[_attendanceDate.weekday] ?? '';

  String get attendanceHijriDateString {
    HijriCalendar.setLocal('ar');
    final h = HijriCalendar.fromDate(_attendanceDate);
    return '${h.hDay} ${h.longMonthName} ${h.hYear}هـ';
  }

  String get attendanceFullDisplayDate => '$currentDayName - $attendanceHijriDateString';
  String get attendanceDateString =>
      DateFormat('yyyy-MM-dd').format(_attendanceDate);

  final List<GradeModel> _grades = [
    GradeModel(
      id: 1,
      studentId: 1,
      testTitle: "اختبار جزء الذاريات",
      category: "حفظ جديد",
      score: 98,
      maxScore: 100,
      date: "2026-03-10",
      notes: "ممتاز جداً مع ترتيل متقن",
    ),
  ];
  List<GradeModel> get grades => _grades;

  void addCircle(CircleModel circle) {
    if (!isAdmin) return;
    _circles.add(circle);
    _persist(_storage.saveCircles(_circles));
    notifyListeners();
  }

  void updateCircle(CircleModel circle) {
    if (!isAdmin) return;
    final index = _circles.indexWhere((c) => c.id == circle.id);
    if (index >= 0) {
      _circles[index] = circle;
      for (int i = 0; i < _students.length; i++) {
        if (_students[i].circleId == circle.id) {
          _students[i] = _students[i].copyWith(circleName: circle.name);
        }
      }
      _persistAll([
        _storage.saveCircles(_circles),
        _storage.saveStudents(_students),
      ]);
      notifyListeners();
    }
  }

  void deleteCircle(int circleId) {
    if (!isAdmin) return;
    _circles.removeWhere((c) => c.id == circleId);
    final removedStudentIds =
        _students.where((s) => s.circleId == circleId).map((s) => s.id).toSet();
    _students.removeWhere((s) => s.circleId == circleId);
    _attendance.removeWhere((a) =>
        a.circleId == circleId || removedStudentIds.contains(a.studentId));
    _grades.removeWhere((g) => removedStudentIds.contains(g.studentId));
    if (_selectedAttendanceCircleId == circleId && _circles.isNotEmpty) {
      _selectedAttendanceCircleId = _circles.first.id;
    }
    _persistAll([
      _storage.saveCircles(_circles),
      _storage.saveStudents(_students),
      _storage.saveAttendance(_attendance),
      _storage.saveGrades(_grades),
    ]);
    notifyListeners();
  }

  void addCurriculum(CurriculumModel curriculum) {
    if (!isAdmin) return;
    _curricula.add(curriculum);
    _persist(_storage.saveCurricula(_curricula));
    notifyListeners();
  }

  void updateCurriculum(CurriculumModel curriculum) {
    if (!isAdmin) return;
    final index = _curricula.indexWhere((c) => c.id == curriculum.id);
    if (index >= 0) {
      _curricula[index] = curriculum;
      _persist(_storage.saveCurricula(_curricula));
      notifyListeners();
    }
  }

  void deleteCurriculum(int curriculumId) {
    if (!isAdmin) return;
    _curricula.removeWhere((c) => c.id == curriculumId);
    _persist(_storage.saveCurricula(_curricula));
    notifyListeners();
  }

  void addStudyPlan(StudyPlanModel plan) {
    if (!isAdmin) return;
    _studyPlans.add(plan);
    _persist(_storage.saveStudyPlans(_studyPlans));
    notifyListeners();
  }

  void updateStudyPlan(StudyPlanModel plan) {
    if (!isAdmin) return;
    final index = _studyPlans.indexWhere((p) => p.id == plan.id);
    if (index >= 0) {
      _studyPlans[index] = plan;
      _persist(_storage.saveStudyPlans(_studyPlans));
      notifyListeners();
    }
  }

  void deleteStudyPlan(int planId) {
    if (!isAdmin) return;
    _studyPlans.removeWhere((p) => p.id == planId);
    _persist(_storage.saveStudyPlans(_studyPlans));
    notifyListeners();
  }

  void addStudent(StudentModel student) {
    if (!isAdmin) return;
    _students.add(student);
    _persist(_storage.saveStudents(_students));
    notifyListeners();
  }

  void updateStudent(StudentModel student) {
    if (!isAdmin) return;
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index >= 0) {
      _students[index] = student;
      _persist(_storage.saveStudents(_students));
      notifyListeners();
    }
  }

  void deleteStudent(int studentId) {
    if (!isAdmin) return;
    _students.removeWhere((s) => s.id == studentId);
    _attendance.removeWhere((a) => a.studentId == studentId);
    _grades.removeWhere((g) => g.studentId == studentId);
    _persistAll([
      _storage.saveStudents(_students),
      _storage.saveAttendance(_attendance),
      _storage.saveGrades(_grades),
    ]);
    notifyListeners();
  }

  void setAttendanceCircle(int circleId) {
    _selectedAttendanceCircleId = circleId;
    notifyListeners();
  }

  void shiftAttendanceDate(int days) {
    _attendanceDate = _attendanceDate.add(Duration(days: days));
    notifyListeners();
  }

  AttendanceModel getOrCreateAttendance(int studentId, int circleId, {String? session}) {
    final dateStr = attendanceDateString;
    final existing = _attendance.firstWhere(
      (a) => a.studentId == studentId && a.date == dateStr && a.session == (session ?? _selectedSession),
      orElse: () => AttendanceModel(
        id: DateTime.now().millisecondsSinceEpoch + studentId,
        studentId: studentId,
        circleId: circleId,
        date: dateStr,
        status: 'حاضر',
      ),
    );
    if (!_attendance.contains(existing)) {
      _attendance.add(existing);
    }
    return existing;
  }

  void updateAttendanceStatus(int studentId, String status, {String? session, int? circleId}) {
    if (!isAdmin) return;
    final dateStr = attendanceDateString;
    final index = _attendance
        .indexWhere((a) =>
            a.studentId == studentId &&
            a.date == dateStr &&
            a.session == (session ?? _selectedSession));
    if (index >= 0) {
      _attendance[index] = _attendance[index].copyWith(status: status);
    } else {
      _attendance.add(AttendanceModel(
        id: DateTime.now().millisecondsSinceEpoch,
        studentId: studentId,
        circleId: circleId ??
            (_students
                .cast<StudentModel?>()
                .firstWhere((s) => s?.id == studentId, orElse: () => null)
                ?.circleId ??
                (_selectedAttendanceCircleId == 0
                    ? (_circles.isNotEmpty ? _circles.first.id : 1)
                    : _selectedAttendanceCircleId)),
        date: dateStr,
        session: session ?? _selectedSession,
        status: status,
      ));
    }
    _persist(_storage.saveAttendance(_attendance));
    notifyListeners();
  }

  void updateAttendanceNote(int studentId, String note, {String? session}) {
    if (!isAdmin) return;
    final dateStr = attendanceDateString;
    final index = _attendance
        .indexWhere((a) =>
            a.studentId == studentId &&
            a.date == dateStr &&
            a.session == (session ?? _selectedSession));
    if (index >= 0) {
      _attendance[index] = _attendance[index].copyWith(notes: note);
      _persist(_storage.saveAttendance(_attendance));
      notifyListeners();
    }
  }

  void markAllPresent({String? session}) {
    if (!isAdmin) return;
    final targetSession = session ?? _selectedSession;
    final dateStr = attendanceDateString;
    final circleStudents = _selectedAttendanceCircleId == 0
        ? _students
        : _students.where((s) => s.circleId == _selectedAttendanceCircleId);
    for (var s in circleStudents) {
      final index = _attendance.indexWhere((a) =>
          a.studentId == s.id &&
          a.date == dateStr &&
          a.session == targetSession);
      if (index >= 0) {
        _attendance[index] = _attendance[index].copyWith(status: 'حاضر');
      } else {
        _attendance.add(AttendanceModel(
          id: DateTime.now().millisecondsSinceEpoch + s.id,
          studentId: s.id,
          circleId: s.circleId,
          date: dateStr,
          session: targetSession,
          status: 'حاضر',
        ));
      }
    }
    _persist(_storage.saveAttendance(_attendance));
    notifyListeners();
  }

  void updateStudentEvaluation(
    int studentId, {
    double? dawahScore,
    double? behaviorScore,
  }) {
    if (!isAdmin) return;
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index >= 0) {
      _students[index] = _students[index].copyWith(
        dawahScore: dawahScore ?? _students[index].dawahScore,
        behaviorScore: behaviorScore ?? _students[index].behaviorScore,
      );
      _persist(_storage.saveStudents(_students));
      notifyListeners();
    }
  }

  void setStudentMonthlyEvaluation({
    required int studentId,
    required String month,
    required String monthName,
    required double dawahScore,
    required double behaviorScore,
    String notes = '',
  }) {
    if (!isAdmin) return;
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index >= 0) {
      final student = _students[index];
      final evals = List<MonthlyEvaluation>.from(student.monthlyEvaluations);
      final existingIndex = evals.indexWhere((e) => e.month == month);
      final newEval = MonthlyEvaluation(
        id: existingIndex >= 0
            ? evals[existingIndex].id
            : DateTime.now().millisecondsSinceEpoch.toString(),
        studentId: studentId,
        month: month,
        monthName: monthName,
        dawahScore: dawahScore,
        behaviorScore: behaviorScore,
        notes: notes,
        evaluatedAt: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );
      if (existingIndex >= 0) {
        evals[existingIndex] = newEval;
      } else {
        evals.add(newEval);
      }
      _students[index] = student.copyWith(
        monthlyEvaluations: evals,
        dawahScore: dawahScore,
        behaviorScore: behaviorScore,
      );
      _persist(_storage.saveStudents(_students));
      notifyListeners();
    }
  }

  void deleteStudentMonthlyEvaluation(int studentId, String month) {
    if (!isAdmin) return;
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index >= 0) {
      final student = _students[index];
      final evals =
          student.monthlyEvaluations.where((e) => e.month != month).toList();
      final latest = evals.isNotEmpty ? evals.last : null;
      _students[index] = student.copyWith(
        monthlyEvaluations: evals,
        dawahScore: latest?.dawahScore ?? 10.0,
        behaviorScore: latest?.behaviorScore ?? 10.0,
      );
      _persist(_storage.saveStudents(_students));
      notifyListeners();
    }
  }

  /*
    if (!isAdmin) return;
    final dateStr = attendanceDateString;
    final circleStudents =
        _students.where((s) => s.circleId == _selectedAttendanceCircleId);
    for (var s in circleStudents) {
      final index = _attendance
          .indexWhere((a) => a.studentId == s.id && a.date == dateStr);
      if (index >= 0) {
        _attendance[index] = _attendance[index].copyWith(status: 'حاضر');
      } else {
        _attendance.add(AttendanceModel(
          id: DateTime.now().millisecondsSinceEpoch + s.id,
          studentId: s.id,
          circleId: s.circleId,
          date: dateStr,
          status: 'حاضر',
        ));
      }
    }
    _persist(_storage.saveAttendance(_attendance));
    notifyListeners();
  }

  */

  void addGrade(GradeModel grade) {
    if (!isAdmin) return;
    _grades.add(grade);
    _persist(_storage.saveGrades(_grades));
    notifyListeners();
  }

  void updateGrade(GradeModel grade) {
    if (!isAdmin) return;
    final index = _grades.indexWhere((g) => g.id == grade.id);
    if (index >= 0) {
      _grades[index] = grade;
      _persist(_storage.saveGrades(_grades));
      notifyListeners();
    }
  }

  void deleteGrade(int gradeId) {
    if (!isAdmin) return;
    _grades.removeWhere((g) => g.id == gradeId);
    _persist(_storage.saveGrades(_grades));
    notifyListeners();
  }

  // ─── Storage Management & Backup ───────────────────────────────────────────

  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      return await _storage.getStorageStats();
    } catch (e) {
      debugPrint('Error getting storage stats: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> cleanStorage(Map<String, dynamic> options) async {
    try {
      final res = await _storage.cleanStorage(options);
      if (options['clearAllAttendance'] == true) {
        _attendance.clear();
        await _storage.saveAttendance(_attendance);
        notifyListeners();
      } else if (options['clearOldAttendanceDays'] != null) {
        final days = options['clearOldAttendanceDays'] as int;
        final cutoff = DateTime.now().subtract(Duration(days: days));
        final cutoffStr = DateFormat('yyyy-MM-dd').format(cutoff);
        _attendance.removeWhere((a) => a.date.compareTo(cutoffStr) < 0);
        await _storage.saveAttendance(_attendance);
        notifyListeners();
      }
      return res;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> exportFullBackupToExcel(BuildContext context) async {
    final buffer = StringBuffer();
    buffer.write('''<?xml version="1.0" encoding="UTF-8"?>
<?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:o="urn:schemas-microsoft-com:office:office"
 xmlns:x="urn:schemas-microsoft-com:office:excel"
 xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">
 <Styles>
  <Style ss:ID="Default" ss:Name="Normal">
   <Alignment ss:Vertical="Center"/>
   <Font ss:FontName="Calibri" ss:Size="11" ss:Color="#000000"/>
  </Style>
  <Style ss:ID="HeaderStyle">
   <Font ss:FontName="Calibri" ss:Bold="1" ss:Color="#FFFFFF" ss:Size="11"/>
   <Interior ss:Color="#047857" ss:Pattern="Solid"/>
   <Alignment ss:Horizontal="Center" ss:Vertical="Center"/>
   <Borders>
    <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#065F46"/>
   </Borders>
  </Style>
  <Style ss:ID="DataStyle">
   <Alignment ss:Horizontal="Right" ss:Vertical="Center"/>
   <Borders>
    <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
   </Borders>
  </Style>
 </Styles>''');

    String xmlEscape(dynamic v) {
      if (v == null) return '';
      return v.toString()
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;')
          .replaceAll('"', '&quot;')
          .replaceAll("'", '&apos;');
    }

    String xmlRow(List<dynamic> cells, {bool isHeader = false}) {
      final style = isHeader ? 'ss:StyleID="HeaderStyle"' : 'ss:StyleID="DataStyle"';
      final cellsXml = cells.map((cell) {
        final type = (cell is num) ? 'Number' : 'String';
        final val = xmlEscape(cell);
        return '<Cell><Data ss:Type="' + type + '">' + val + '</Data></Cell>';
      }).join('');
      return '<Row ' + style + '>' + cellsXml + '</Row>\n';
    }

    // Sheet 1: الطلاب
    buffer.write('\n <Worksheet ss:Name="الطلاب" ss:RightToLeft="1"><Table>\n');
    buffer.write(xmlRow(['المعرف', 'رقم القيد', 'اسم الطالب', 'كود الباركود', 'كود QR', 'الحلقة', 'هاتف ولي الأمر', 'هاتف الطالب', 'العمر', 'المرحلة الدراسية', 'الأجزاء المحفوظة', 'ملاحظات'], isHeader: true));
    for (var s in _students) {
      buffer.write(xmlRow([
        s.id,
        s.studentCode,
        s.name,
        s.studentCode,
        s.studentCode,
        s.circleName,
        s.guardianPhone,
        s.studentPhone,
        s.age,
        s.educationalLevel,
        s.memorizedParts,
        s.notes,
      ]));
    }
    buffer.write('</Table></Worksheet>\n');

    // Sheet 2: الحلقات
    buffer.write('\n <Worksheet ss:Name="الحلقات" ss:RightToLeft="1"><Table>\n');
    buffer.write(xmlRow(['المعرف', 'اسم الحلقة', 'المعلم المسؤول', 'التوقيت', 'المقر / المصلى', 'السعة القصوى', 'الوصف'], isHeader: true));
    for (var c in _circles) {
      buffer.write(xmlRow([
        c.id,
        c.name,
        c.teacherName,
        c.timing,
        c.location,
        c.maxCapacity,
        c.description,
      ]));
    }
    buffer.write('</Table></Worksheet>\n');

    // Sheet 3: المستخدمين
    buffer.write('\n <Worksheet ss:Name="المستخدمين" ss:RightToLeft="1"><Table>\n');
    buffer.write(xmlRow(['المعرف', 'اسم المستخدم', 'الاسم الظاهر', 'نوع الحساب / الدور', 'رقم القيد المرتبط'], isHeader: true));
    for (var u in _users) {
      final roleText = u.role == UserRole.admin ? 'مدير نظام' : (u.role == UserRole.parent ? 'ولي أمر' : 'معلم');
      buffer.write(xmlRow([
        u.id,
        u.username,
        u.displayName,
        roleText,
        u.studentCode,
      ]));
    }
    buffer.write('</Table></Worksheet>\n');

    // Sheet 4: سجلات التحضير
    buffer.write('\n <Worksheet ss:Name="سجلات_التحضير" ss:RightToLeft="1"><Table>\n');
    buffer.write(xmlRow(['المعرف', 'التاريخ الميلادي', 'التاريخ الهجري', 'الفترة', 'رقم قيد الطالب', 'اسم الطالب', 'الحلقة', 'الحالة', 'ملاحظات'], isHeader: true));
    final studentMap = {for (var s in _students) s.id: s};
    final circleMap = {for (var c in _circles) c.id: c.name};
    for (var a in _attendance) {
      final s = studentMap[a.studentId];
      final sessionText = a.session == 'isha' ? 'حلقة العشاء' : 'حلقة المغرب';
      final circleName = s?.circleName ?? circleMap[a.circleId] ?? '';
      String hijriStr = '';
      try {
        final dt = DateTime.tryParse(a.date);
        if (dt != null) {
          final h = HijriCalendar.fromDate(dt);
          hijriStr = '${h.hYear}/${h.hMonth}/${h.hDay}';
        }
      } catch (_) {}
      buffer.write(xmlRow([
        a.id,
        a.date,
        hijriStr,
        sessionText,
        s?.studentCode ?? '',
        s?.name ?? '',
        circleName,
        a.status,
        a.notes,
      ]));
    }
    buffer.write('</Table></Worksheet>\n');

    // Sheet 5: التقييمات الشهرية
    buffer.write('\n <Worksheet ss:Name="التقييمات_الشهرية" ss:RightToLeft="1"><Table>\n');
    buffer.write(xmlRow(['رقم قيد الطالب', 'اسم الطالب', 'الحلقة', 'الشهر الهجري', 'درجة الدعوة (من 10)', 'درجة السلوك (من 10)', 'المعدل الشهري', 'التقدير', 'ملاحظات'], isHeader: true));
    for (var s in _students) {
      for (var e in s.monthlyEvaluations) {
        final avg = ((e.dawahScore + e.behaviorScore) / 2).toStringAsFixed(1);
        final rating = double.parse(avg) >= 9 ? 'ممتاز' : (double.parse(avg) >= 8 ? 'جيد جداً' : (double.parse(avg) >= 7 ? 'جيد' : 'مقبول'));
        buffer.write(xmlRow([
          s.studentCode,
          s.name,
          s.circleName,
          e.month,
          e.dawahScore,
          e.behaviorScore,
          avg,
          rating,
          e.notes,
        ]));
      }
    }
    buffer.write('</Table></Worksheet>\n');

    // Sheet 6: المناهج والخطط
    buffer.write('\n <Worksheet ss:Name="المناهج_والخطط" ss:RightToLeft="1"><Table>\n');
    buffer.write(xmlRow(['النوع', 'العنوان', 'التصنيف / الفئة', 'المؤلف / المعلم', 'عدد الدروس / الأسابيع', 'التركيز التربوي', 'الحالة'], isHeader: true));
    for (var m in _curricula) {
      buffer.write(xmlRow(['منهج دراسي', m.title, m.category, m.author, m.totalLessons, m.targetLevel, 'معتمد']));
    }
    for (var p in _studyPlans) {
      buffer.write(xmlRow(['خطة حفظ', p.title, p.circleCategory, '', p.durationWeeks, p.educationalFocus, p.status]));
    }
    buffer.write('</Table></Worksheet>\n');

    buffer.write('</Workbook>');

    final bytes = utf8.encode(buffer.toString());
    final dateStr = DateFormat('yyyy_MM_dd').format(DateTime.now());
    final fileName = 'halqat_full_backup_$dateStr.xls';

    await Share.shareXFiles(
      [
        XFile.fromData(
          bytes,
          name: fileName,
          mimeType: 'application/vnd.ms-excel',
        ),
      ],
      text: 'نسخة احتياطية شاملة لقاعدة بيانات منظومة حلقات القرآن الكريم',
    );
  }
}
