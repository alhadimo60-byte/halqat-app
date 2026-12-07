import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_provider.dart';
import '../models.dart';

class UsersManagementScreen extends StatelessWidget {
  const UsersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final users = provider.users;
    final currentUserId = provider.currentUser?.id;

    final totalAdmins = users.where((u) => u.role == UserRole.admin).length;
    final totalTeachers = users.where((u) => u.role == UserRole.user).length;
    final totalParents = users.where((u) => u.role == UserRole.parent).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة واستعراض المستخدمين',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF065F46),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.table_chart_outlined, color: Colors.white),
            tooltip: 'تصدير نسخة احتياطية من قاعدة البيانات (Excel)',
            onPressed: () => _exportBackup(context),
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services_outlined, color: Colors.white),
            tooltip: 'إدارة ومسح السجلات لتوفير مساحة التخزين',
            onPressed: () => _showStorageManagementDialog(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddUserDialog(context),
        backgroundColor: const Color(0xFF047857),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('إضافة مستخدم جديد'),
      ),
      body: Column(
        children: [
          // Stat Summary Cards
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFECFDF5),
            child: Row(
              children: [
                _buildStatCard(
                  title: 'إجمالي الحسابات',
                  count: users.length.toString(),
                  icon: Icons.people,
                  color: const Color(0xFF065F46),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  title: 'المدراء',
                  count: totalAdmins.toString(),
                  icon: Icons.admin_panel_settings,
                  color: const Color(0xFF047857),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  title: 'المعلمون',
                  count: totalTeachers.toString(),
                  icon: Icons.school,
                  color: const Color(0xFF2563EB),
                ),
                const SizedBox(width: 8),
                _buildStatCard(
                  title: 'أولياء الأمور',
                  count: totalParents.toString(),
                  icon: Icons.family_restroom,
                  color: const Color(0xFFD97706),
                ),
              ],
            ),
          ),

          // User List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final isCurrent = user.id == currentUserId;
                final isAdminUser = user.role == UserRole.admin;
                final isParentUser = user.role == UserRole.parent;

                Color roleColor = const Color(0xFF2563EB);
                IconData roleIcon = Icons.school;
                String roleTitle = 'معلم / مستخدم';

                if (isAdminUser) {
                  roleColor = const Color(0xFF047857);
                  roleIcon = Icons.shield;
                  roleTitle = 'مدير النظام';
                } else if (isParentUser) {
                  roleColor = const Color(0xFFD97706);
                  roleIcon = Icons.family_restroom;
                  roleTitle = 'ولي أمر';
                }

                // Matched student names for parent
                final linkedCodes = user.studentCode
                    .split(',')
                    .map((c) => c.trim().toLowerCase())
                    .where((c) => c.isNotEmpty)
                    .toSet();

                final matchedStudents = provider.allStudents
                    .where((s) => linkedCodes.contains(s.studentCode.trim().toLowerCase()))
                    .toList();

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: roleColor,
                              foregroundColor: Colors.white,
                              child: Text(
                                user.displayName.isNotEmpty
                                    ? user.displayName[0]
                                    : 'U',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Name & Username
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          user.displayName,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (isCurrent) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.amber[100],
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'حسابك الحالي',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.amber[900],
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '@${user.username}',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[600],
                                        fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),

                            // Role Chip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: roleColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: roleColor),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(roleIcon, size: 14, color: roleColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    roleTitle,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: roleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!user.isActive) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.red[300]!),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.block,
                                        size: 13, color: Colors.red[700]),
                                    const SizedBox(width: 4),
                                    Text(
                                      'معطل',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Linked students badge for parent
                        if (isParentUser && user.studentCode.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.amber[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber[300]!),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.link,
                                    size: 16, color: Color(0xFFD97706)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    matchedStudents.isNotEmpty
                                        ? 'الطلاب المرتبطون: ${matchedStudents.map((s) => "${s.name} (${s.studentCode})").join("، ")}'
                                        : 'رقم القيد المرتبط: ${user.studentCode}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF92400E)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // Info row
                        Row(
                          children: [
                            if (user.phone.isNotEmpty) ...[
                              Icon(Icons.phone,
                                  size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(user.phone,
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[700])),
                              const SizedBox(width: 16),
                            ],
                            Icon(Icons.calendar_today,
                                size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text('تاريخ التسجيل: ${user.createdAt}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[700])),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Action Buttons for this user
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Edit Button
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  size: 20, color: Color(0xFF047857)),
                              tooltip: 'تعديل بيانات المستخدم والصلاحيات',
                              onPressed: () =>
                                  _showEditUserDialog(context, user),
                            ),

                            // Delete Button
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                size: 20,
                                color:
                                    isCurrent ? Colors.grey[400] : Colors.red,
                              ),
                              tooltip: isCurrent
                                  ? 'لا يمكن حذف حسابك الحالي'
                                  : 'حذف المستخدم',
                              onPressed: isCurrent
                                  ? null
                                  : () => _confirmDeleteUser(context, user),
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

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              count,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 10, color: Colors.grey[700]),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final provider = context.read<AppProvider>();
    final nameCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final studentCodeCtrl = TextEditingController();
    UserRole selectedRole = UserRole.user;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('إضافة مستخدم جديد'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'الاسم الكامل')),
                TextField(
                    controller: userCtrl,
                    decoration: const InputDecoration(
                        labelText: 'اسم المستخدم (أحرف إنجليزية)')),
                TextField(
                    controller: passCtrl,
                    decoration:
                        const InputDecoration(labelText: 'كلمة المرور')),
                TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(labelText: 'صلاحية الحساب'),
                  items: const [
                    DropdownMenuItem(
                        value: UserRole.user,
                        child: Text('معلم / مستخدم (تصفح وتحضير)')),
                    DropdownMenuItem(
                        value: UserRole.parent,
                        child: Text('ولي أمر (مربوط برقم القيد)')),
                    DropdownMenuItem(
                        value: UserRole.admin,
                        child: Text('مدير النظام (صلاحيات كاملة)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => selectedRole = val);
                  },
                ),
                if (selectedRole == UserRole.parent) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: studentCodeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'رقم قيد الطالب أو الطلاب المرتبطين',
                      hintText: 'مثال: STD-201 أو STD-201, STD-202',
                      prefixIcon: Icon(Icons.link, color: Color(0xFFD97706)),
                      helperText: 'أدخل رقم القيد أو انقر على الطالب أدناه لربطه',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: provider.allStudents.map((s) {
                      final isSelected = studentCodeCtrl.text
                          .toLowerCase()
                          .contains(s.studentCode.toLowerCase());
                      return ActionChip(
                        avatar: Icon(isSelected ? Icons.check : Icons.school, size: 14),
                        label: Text('${s.name} (${s.studentCode})',
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor:
                            isSelected ? Colors.amber[100] : Colors.grey[100],
                        onPressed: () {
                          setState(() {
                            final currentCodes = studentCodeCtrl.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();
                            if (currentCodes.contains(s.studentCode)) {
                              currentCodes.remove(s.studentCode);
                            } else {
                              currentCodes.add(s.studentCode);
                            }
                            studentCodeCtrl.text = currentCodes.join(', ');
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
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
              onPressed: () async {
                final username = userCtrl.text.trim().toLowerCase();
                final password = passCtrl.text.trim();
                final name = nameCtrl.text.trim();
                if (username.isEmpty || password.isEmpty || name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى ملء جميع الحقول المطلوبة (الاسم، اسم المستخدم، كلمة المرور)'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                if (provider.isCloudMode && password.length < 9) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('كلمة المرور السحابية يجب أن تكون 9 خانات على الأقل'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                final exists = provider.users.any((u) =>
                    u.username.toLowerCase() == username);
                if (exists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('اسم المستخدم مسجل مسبقاً'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                Navigator.pop(ctx);
                try {
                  await provider.adminCreateUser(UserModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    username: username,
                    password: password,
                    displayName: name,
                    role: selectedRole,
                    phone: phoneCtrl.text.trim(),
                    studentCode: studentCodeCtrl.text.trim(),
                    createdAt: DateTime.now().toString().split(' ')[0],
                  ));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تمت إضافة المستخدم "$name" بنجاح'),
                        backgroundColor: const Color(0xFF047857),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تعذر إضافة المستخدم: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, UserModel user) {
    final provider = context.read<AppProvider>();
    final cloudMode = provider.isCloudMode;
    final nameCtrl = TextEditingController(text: user.displayName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final studentCodeCtrl = TextEditingController(text: user.studentCode);
    final passCtrl =
        TextEditingController(text: cloudMode ? '' : user.password);
    UserRole selectedRole = user.role;
    bool isActive = user.isActive;
    final isCurrent = user.id == provider.currentUser?.id;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.edit, color: Color(0xFF047857)),
              SizedBox(width: 8),
              Text('تعديل بيانات المستخدم'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('اسم المستخدم: @${user.username}',
                    style: TextStyle(
                        color: Colors.grey[600], fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'الاسم الكامل')),
                TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                TextField(
                  controller: passCtrl,
                  decoration: InputDecoration(
                    labelText: cloudMode
                        ? 'كلمة المرور الجديدة (اختياري)'
                        : 'كلمة المرور',
                    helperText: cloudMode
                        ? 'اتركه فارغًا للإبقاء على كلمة المرور الحالية'
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(labelText: 'الصلاحية'),
                  items: const [
                    DropdownMenuItem(
                        value: UserRole.user,
                        child: Text('معلم / مستخدم (تصفح وتحضير)')),
                    DropdownMenuItem(
                        value: UserRole.parent,
                        child: Text('ولي أمر (مربوط برقم القيد)')),
                    DropdownMenuItem(
                        value: UserRole.admin,
                        child: Text('مدير النظام (صلاحيات كاملة)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => selectedRole = val);
                  },
                ),
                if (!isCurrent) ...[
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('حالة الحساب'),
                    subtitle: Text(
                      isActive
                          ? 'نشط (مسموح له بالدخول للنظام)'
                          : 'معطل (محظور من الدخول للنظام)',
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive ? const Color(0xFF047857) : Colors.red,
                      ),
                    ),
                    value: isActive,
                    activeThumbColor: const Color(0xFF047857),
                    onChanged: (val) => setState(() => isActive = val),
                  ),
                ],
                if (selectedRole == UserRole.parent) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: studentCodeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'رقم قيد الطالب أو الطلاب المرتبطين',
                      hintText: 'مثال: STD-201 أو STD-201, STD-202',
                      prefixIcon: Icon(Icons.link, color: Color(0xFFD97706)),
                      helperText: 'أدخل رقم القيد أو انقر على الطالب أدناه لربطه',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: provider.allStudents.map((s) {
                      final isSelected = studentCodeCtrl.text
                          .toLowerCase()
                          .contains(s.studentCode.toLowerCase());
                      return ActionChip(
                        avatar: Icon(isSelected ? Icons.check : Icons.school, size: 14),
                        label: Text('${s.name} (${s.studentCode})',
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor:
                            isSelected ? Colors.amber[100] : Colors.grey[100],
                        onPressed: () {
                          setState(() {
                            final currentCodes = studentCodeCtrl.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();
                            if (currentCodes.contains(s.studentCode)) {
                              currentCodes.remove(s.studentCode);
                            } else {
                              currentCodes.add(s.studentCode);
                            }
                            studentCodeCtrl.text = currentCodes.join(', ');
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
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
              onPressed: () async {
                final password = passCtrl.text.trim();
                final name = nameCtrl.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى إدخال اسم المستخدم الكامل'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                if (cloudMode && password.isNotEmpty && password.length < 9) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('كلمة المرور يجب أن تتكون من 9 خانات على الأقل'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                Navigator.pop(ctx);
                try {
                  await provider.updateUser(user.copyWith(
                    displayName: name,
                    phone: phoneCtrl.text.trim(),
                    studentCode: studentCodeCtrl.text.trim(),
                    password: password.isEmpty ? '' : password,
                    role: selectedRole,
                    isActive: isActive,
                  ));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم تحديث بيانات "$name" بنجاح'),
                        backgroundColor: const Color(0xFF047857),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تعذر تحديث المستخدم: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('حفظ التعديل'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteUser(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('حذف الحساب'),
          ],
        ),
        content: Text(
            'هل أنت متأكد من رغبتك في حذف حساب "${user.displayName}" (@${user.username}) نهائياً؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<AppProvider>().deleteUser(user.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('تم حذف المستخدم "${user.displayName}" بنجاح'),
                      backgroundColor: const Color(0xFF047857),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('تعذر حذف المستخدم: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('تأكيد الحذف'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 12),
            Text('جاري إنشاء وتصدير النسخة الاحتياطية الشاملة (Excel)...'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
    try {
      await context.read<AppProvider>().exportFullBackupToExcel(context);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('تعذر تصدير النسخة الاحتياطية: $e'),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  void _showStorageManagementDialog(BuildContext context) {
    final provider = context.read<AppProvider>();
    Map<String, dynamic>? stats;
    bool isLoading = true;
    bool isProcessing = false;
    String statusMessage = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          if (isLoading) {
            provider.getStorageStats().then((data) {
              if (ctx.mounted) {
                setState(() {
                  stats = data;
                  isLoading = false;
                });
              }
            }).catchError((_) {
              if (ctx.mounted) {
                setState(() {
                  isLoading = false;
                });
              }
            });
          }

          final dbSize = stats?['dbSizeFormatted'] ?? 'غير محدد';
          final attCount = stats?['attendanceCount'] ?? provider.attendance.length;
          final evalCount = stats?['evaluationsCount'] ??
              provider.students.fold<int>(0, (sum, s) => sum + s.monthlyEvaluations.length);
          final sessionsCount = stats?['sessionsCount'] ?? 0;
          final loginAttemptsCount = stats?['loginAttemptsCount'] ?? 0;

          Future<void> runCleanAction({
            bool clearLoginAttempts = false,
            bool clearExpiredSessions = false,
            int? clearOldAttendanceDays,
            bool clearAllAttendance = false,
            bool vacuum = true,
            required String title,
          }) async {
            setState(() {
              isProcessing = true;
              statusMessage = 'جاري $title...';
            });
            try {
              final result = await provider.cleanStorage({
                'clearLoginAttempts': clearLoginAttempts,
                'clearExpiredSessions': clearExpiredSessions,
                'clearOldAttendanceDays': clearOldAttendanceDays,
                'clearAllAttendance': clearAllAttendance,
                'vacuum': vacuum,
              });
              final updatedStats = await provider.getStorageStats();
              if (ctx.mounted) {
                setState(() {
                  stats = updatedStats;
                  isProcessing = false;
                  final freed = result['freedFormatted'] ?? '0 KB';
                  statusMessage = 'تم بنجاح! تم تحرير $freed من مساحة التخزين.';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('اكتملت العملية: تم تحرير ${result['freedFormatted'] ?? 'المساحة'} بنجاح'),
                    backgroundColor: const Color(0xFF047857),
                  ),
                );
              }
            } catch (e) {
              if (ctx.mounted) {
                setState(() {
                  isProcessing = false;
                  statusMessage = 'حدث خطأ: $e';
                });
              }
            }
          }

          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.cleaning_services, color: Color(0xFF047857)),
                SizedBox(width: 8),
                Text('إدارة ومسح السجلات (توفير المساحة)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Storage Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.storage, size: 18, color: Color(0xFF334155)),
                                SizedBox(width: 6),
                                Text('حالة القرص وقاعدة البيانات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B))),
                              ],
                            ),
                            const Divider(height: 16),
                            if (isLoading)
                              const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2)))
                            else ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('حجم قاعدة البيانات الفعلي:'),
                                  Text(dbSize.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('سجلات التحضير المخزنة:'),
                                  Text('$attCount سجل', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('التقييمات الشهرية المرصودة:'),
                                  Text('$evalCount تقييم', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              if (sessionsCount > 0 || loginAttemptsCount > 0) ...[
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('جلسات ومحاولات دخول مؤقتة:'),
                                    Text('${sessionsCount + loginAttemptsCount} سجل', style: const TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (isProcessing) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                              const SizedBox(width: 10),
                              Expanded(child: Text(statusMessage, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ] else if (statusMessage.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Text(statusMessage, style: const TextStyle(fontSize: 12, color: Color(0xFF065F46), fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 14),
                      ],

                      const Text('خيارات التحكم وتفريغ المساحة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF065F46))),
                      const SizedBox(height: 8),

                      // Action 1: Clean Sessions & Logins (Safe)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          side: const BorderSide(color: Color(0xFF047857)),
                        ),
                        icon: const Icon(Icons.cleaning_services, size: 18, color: Color(0xFF047857)),
                        label: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('تنظيف الجلسات وسجلات الدخول (آمن 100%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            Text('يحذف الجلسات المنتهية ومحاولات الدخول القديمة مع ضغط القرص', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                        onPressed: isProcessing
                            ? null
                            : () => runCleanAction(
                                  clearLoginAttempts: true,
                                  clearExpiredSessions: true,
                                  vacuum: true,
                                  title: 'تنظيف الجلسات المنتهية وضغط القرص',
                                ),
                      ),
                      const SizedBox(height: 8),

                      // Action 2: Purge Attendance older than 30 days
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          side: const BorderSide(color: Color(0xFFD97706)),
                        ),
                        icon: const Icon(Icons.history, size: 18, color: Color(0xFFD97706)),
                        label: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('مسح سجلات التحضير الأقدم من شهر (30 يوماً)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFB45309))),
                            Text('يبقي آخر شهر من التحضير ويحذف ما قبله لتوفير المساحة', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                        onPressed: isProcessing
                            ? null
                            : () {
                                showDialog(
                                  context: ctx,
                                  builder: (c) => AlertDialog(
                                    title: const Row(
                                      children: [
                                        Icon(Icons.warning_amber, color: Colors.amber),
                                        SizedBox(width: 8),
                                        Text('تأكيد مسح التحضير القديم'),
                                      ],
                                    ),
                                    content: const Text('هل ترغب في مسح سجلات الحضور والغياب الأقدم من 30 يوماً؟ نوصي بتصدير نسخة احتياطية أولاً.'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
                                        onPressed: () {
                                          Navigator.pop(c);
                                          runCleanAction(
                                            clearOldAttendanceDays: 30,
                                            vacuum: true,
                                            title: 'مسح سجلات التحضير الأقدم من 30 يوماً',
                                          );
                                        },
                                        child: const Text('تأكيد المسح'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                      ),
                      const SizedBox(height: 8),

                      // Action 3: Vacuum Now
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          side: const BorderSide(color: Color(0xFF2563EB)),
                        ),
                        icon: const Icon(Icons.compress, size: 18, color: Color(0xFF2563EB)),
                        label: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ضغط وتقليص حجم قاعدة البيانات فوراً (VACUUM)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1D4ED8))),
                            Text('يعيد ترتيب مساحات القرص ويقلص حجم الملف الفعلي دون حذف أي بيانات', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                        onPressed: isProcessing
                            ? null
                            : () => runCleanAction(
                                  vacuum: true,
                                  title: 'ضغط وتقليص قاعدة البيانات',
                                ),
                      ),
                      const SizedBox(height: 8),

                      // Action 4: Clear all attendance (danger)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          side: const BorderSide(color: Colors.red),
                        ),
                        icon: const Icon(Icons.delete_forever, size: 18, color: Colors.red),
                        label: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('مسح كافة سجلات التحضير (تصفير لبدء فصل جديد)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red)),
                            Text('يحذف كل سجلات الحضور فقط مع الاحتفاظ بالطلاب والحلقات والمستخدمين', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                        onPressed: isProcessing
                            ? null
                            : () {
                                showDialog(
                                  context: ctx,
                                  builder: (c) => AlertDialog(
                                    title: const Row(
                                      children: [
                                        Icon(Icons.warning, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('تحذير: تصفير التحضير بالكامل'),
                                      ],
                                    ),
                                    content: const Text('سيتم حذف كافة سجلات الحضور والغياب المسجلة نهائياً. تأكد من تحميل نسخة احتياطية Excel أولاً!'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
                                        onPressed: () {
                                          Navigator.pop(c);
                                          runCleanAction(
                                            clearAllAttendance: true,
                                            vacuum: true,
                                            title: 'تصفير كافة سجلات التحضير',
                                          );
                                        },
                                        child: const Text('تأكيد المسح النهائي'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton.icon(
                icon: const Icon(Icons.table_chart, size: 16),
                label: const Text('أخذ نسخة احتياطية Excel أولاً'),
                onPressed: () => _exportBackup(context),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF047857), foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إغلاق'),
              ),
            ],
          );
        },
      ),
    );
  }
}
