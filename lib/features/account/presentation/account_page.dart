import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_layout.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/member_avatar.dart';
import '../../auth/application/auth_controller.dart';
import '../data/contact_profile_service.dart';
import '../data/member_details_service.dart';
import 'change_password_page.dart';
import 'contact_profile_page.dart';
import 'member_details_page.dart';
import 'widgets/logout_dialog.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({
    super.key,
    required this.authController,
    required this.contactProfile,
    required this.memberDetails,
    required this.onHome,
  });

  final AuthController authController;
  final ContactProfileGateway contactProfile;
  final MemberDetailsGateway memberDetails;
  final VoidCallback onHome;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const LogoutDialog(),
    );
    if (confirmed == true) await authController.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account · Akaunti')),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppLayout.pagePadding,
            8,
            AppLayout.pagePadding,
            28,
          ),
          children: [
            _MemberCard(name: authController.session?.member.fullName ?? ''),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  _AccountTile(
                    icon: Icons.contact_phone_outlined,
                    title: 'Name, phone and email',
                    subtitle: 'Jina, simu na barua pepe',
                    onTap: () => _open(
                      context,
                      ContactProfilePage(
                        gateway: contactProfile,
                        onNameSaved: authController.updateMemberName,
                        onHome: onHome,
                      ),
                    ),
                  ),
                  const Divider(),
                  _AccountTile(
                    icon: Icons.badge_outlined,
                    title: 'My details',
                    subtitle: 'Taarifa zangu',
                    onTap: () => _open(
                      context,
                      MemberDetailsPage(gateway: memberDetails, onHome: onHome),
                    ),
                  ),
                  const Divider(),
                  _AccountTile(
                    icon: Icons.lock_outline_rounded,
                    title: 'Change password',
                    subtitle: 'Badili nenosiri',
                    onTap: () => _open(
                      context,
                      ChangePasswordPage(
                        authController: authController,
                        onHome: onHome,
                      ),
                    ),
                  ),
                  const Divider(),
                  _AccountTile(
                    icon: Icons.logout_rounded,
                    title: 'Sign out',
                    subtitle: 'Ondoka',
                    onTap: () => _confirmLogout(context),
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

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.cardPadding),
        child: Row(
          children: [
            MemberAvatar(name: name, radius: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Text(name, style: Theme.of(context).textTheme.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: textTheme.titleMedium),
      subtitle: Text(subtitle, style: textTheme.bodySmall),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
    );
  }
}
