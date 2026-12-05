import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../suggest/screens/suggest_provider_screen.dart';
import '../../../core/models/app_user.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/providers/location_providers.dart';
import '../../../core/providers/user_providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../auth/providers/auth_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AppUser?> userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: () => ref.invalidate(currentUserProvider),
            icon: const Icon(Icons.refresh, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: userAsync.when(
        loading: () => const LoadingView(message: 'Loading your profile…'),
        error: (_, __) => ErrorView(
          message: 'Could not load your profile.',
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
        data: (user) {
          if (user == null) {
            return const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Not signed in',
              subtitle: 'Please sign in again to see your profile.',
            );
          }
          return _ProfileContent(user: user);
        },
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  final AppUser user;

  const _ProfileContent({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Header card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryTintStrong,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit name',
                onPressed: () => _editName(context, ref, user),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Stats
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.favorite,
                color: AppColors.pink,
                value: '${user.favoriteProviderIds.length}',
                label: 'Favorites',
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: _StatCard(
                icon: Icons.verified,
                color: AppColors.green,
                value: 'Customer',
                label: 'Account type',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const _TileLabel(title: 'Account'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: Icons.my_location,
          title: 'Location access',
          subtitle: _locationSubtitle(ref),
          onTap: () => _handleLocationTile(ref),
        ),

        _SettingsTile(
          icon: Icons.add_business_outlined,
          title: 'Suggest a provider',
          subtitle: 'Recommend a good service provider',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SuggestProviderScreen(),
            ),
          ),
        ),

        _SettingsTile(
          icon: Icons.info_outline,
          title: 'About ForiMadad',
          subtitle: 'Version 1.0.0',
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'ForiMadad',
            applicationVersion: '1.0.0',
            applicationLegalese: 'Local services, on demand.',
            children: const <Widget>[
              SizedBox(height: 10),
              Text(
                'ForiMadad helps you find trusted local service providers — '
                'electricians, plumbers, tutors and more — and contact them '
                'directly by call or WhatsApp.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const _TileLabel(title: 'Session'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: Icons.logout,
          title: 'Log out',
          subtitle: 'You will be signed out of this device',
          iconColor: AppColors.red,
          titleColor: AppColors.red,
          onTap: () => _confirmLogout(context, ref),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'ForiMadad • Made with ❤️ in Lahore',
            style: TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
        ),
      ],
    );
  }

  String _locationSubtitle(WidgetRef ref) {
    final LocationStatus? status = ref.watch(locationStatusProvider).value;
    return switch (status) {
      LocationStatus.granted => 'Enabled — distances show near you',
      LocationStatus.permanentlyDenied => 'Permanently denied — open settings',
      LocationStatus.serviceDisabled => 'GPS is off — enable location services',
      LocationStatus.denied => 'Tap to allow location permission',
      LocationStatus.unableToDetermine => 'Status unavailable',
      null => 'Checking…',
    };
  }

  Future<void> _handleLocationTile(WidgetRef ref) async {
    final LocationStatus? status = ref.read(locationStatusProvider).value;
    switch (status) {
      case LocationStatus.permanentlyDenied:
        await Geolocator.openAppSettings();
      case LocationStatus.serviceDisabled:
        await Geolocator.openLocationSettings();
      case LocationStatus.denied:
      case LocationStatus.unableToDetermine:
        await Geolocator.requestPermission();
      case LocationStatus.granted:
        break;
      case null:
        break;
    }
    ref.invalidate(locationStatusProvider);
    ref.invalidate(currentPositionProvider);
  }

  Future<void> _editName(
      BuildContext context,
      WidgetRef ref,
      AppUser user,
      ) async {
    final String? newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: user.name),
    );

    if (newName == null || newName.isEmpty || newName == user.name) return;

    await ref.read(userRepositoryProvider).updateName(newName);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name updated.')),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will be returned to the sign-in screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TileLabel extends StatelessWidget {
  final String title;

  const _TileLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor == AppColors.red
                ? AppColors.redTint
                : AppColors.primaryTintStrong,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 20, color: iconColor ?? AppColors.primary),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: titleColor ?? AppColors.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.muted,
          size: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller =
  TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'Your full name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
