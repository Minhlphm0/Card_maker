import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.onCards,
    required this.onEdit,
    required this.onLogout,
  });
  final CardMakerUser user;
  final VoidCallback onCards, onLogout;
  final Future<CardMakerUser> Function(String name) onEdit;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Hồ sơ',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 25),
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: const Color(0xFFE8DDFC),
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'M',
                  style: const TextStyle(
                    fontSize: 32,
                    color: AppTheme.plum,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              Text(user.email, style: const TextStyle(color: AppTheme.muted)),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _profileTile(
          Icons.edit_outlined,
          'Chỉnh sửa hồ sơ',
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditProfileScreen(user: user, onSave: onEdit),
            ),
          ),
        ),
        _profileTile(Icons.dashboard_outlined, 'Thiệp của tôi', onCards),
        _profileTile(
          Icons.settings_outlined,
          'Cài đặt',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
        _profileTile(
          Icons.info_outline,
          'Thông tin ứng dụng',
          () => showAboutDialog(
            context: context,
            applicationName: 'CardMaker',
            applicationVersion: '1.0.0',
            children: const [Text('Tạo thiệp theo phong cách của bạn.')],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          label: const Text(
            'Đăng xuất',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    ),
  );
}

Widget _profileTile(IconData icon, String title, VoidCallback tap) => Card(
  child: ListTile(
    onTap: tap,
    leading: Icon(icon, color: AppTheme.plum),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    trailing: const Icon(Icons.chevron_right),
  ),
);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.user,
    required this.onSave,
  });
  final CardMakerUser user;
  final Future<CardMakerUser> Function(String name) onSave;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final n = TextEditingController(text: widget.user.name);
  late final e = TextEditingController(text: widget.user.email);
  bool saving = false;

  @override
  void dispose() {
    n.dispose();
    e.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (n.text.trim().isEmpty) {
      _message(context, 'Họ và tên không được để trống.');
      return;
    }
    setState(() => saving = true);
    try {
      await widget.onSave(n.text.trim());
      if (mounted) {
        Navigator.pop(context);
        _message(context, 'Đã cập nhật họ tên trong Firebase.');
      }
    } on AuthServiceException catch (error) {
      if (mounted) _message(context, error.message);
    } catch (_) {
      if (mounted) {
        _message(context, 'Không thể cập nhật hồ sơ. Vui lòng thử lại.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chỉnh sửa hồ sơ')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFE8DDFC),
            child: Icon(Icons.person, size: 50, color: AppTheme.plum),
          ),
        ),
        const SizedBox(height: 22),
        _field('Họ và tên', n, Icons.person_outline),
        const SizedBox(height: 18),
        _field('Email', e, Icons.mail_outline, readOnly: true),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: saving ? null : _save,
          child: saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Lưu thay đổi'),
        ),
      ],
    ),
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool dark = false, notifications = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cài đặt')),
    body: ListView(
      children: [
        SwitchListTile(
          title: const Text('Chế độ tối'),
          secondary: const Icon(Icons.dark_mode_outlined),
          value: dark,
          onChanged: (v) => setState(() => dark = v),
        ),
        SwitchListTile(
          title: const Text('Thông báo'),
          secondary: const Icon(Icons.notifications_outlined),
          value: notifications,
          onChanged: (v) => setState(() => notifications = v),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Ngôn ngữ'),
          subtitle: const Text('Tiếng Việt'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _message(context, 'Ứng dụng hiện dùng tiếng Việt.'),
        ),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Thông tin ứng dụng'),
          subtitle: Text('CardMaker · Phiên bản 1.0.0'),
        ),
      ],
    ),
  );
}

void _message(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

Widget _field(
  String label,
  TextEditingController controller,
  IconData icon, {
  TextInputType? type,
  bool hide = false,
  VoidCallback? toggle,
  String? Function(String?)? validator,
  bool readOnly = false,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 8),
    TextFormField(
      controller: controller,
      keyboardType: type,
      obscureText: hide,
      readOnly: readOnly,
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon),
        suffixIcon: toggle == null
            ? null
            : IconButton(
                onPressed: toggle,
                icon: Icon(
                  hide
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
      ),
      validator:
          validator ??
          (v) => v == null || v.trim().isEmpty ? 'Vui lòng nhập $label' : null,
    ),
  ],
);
