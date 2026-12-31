import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/utils/formatters.dart';
import 'package:pocketdocs/core/utils/validators.dart';
import 'package:pocketdocs/data/models/profile_model.dart';
import 'package:pocketdocs/data/services/permission_service.dart';

/// Screen 11: Profile and Settings.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _appLockEnabled = false;
  bool _biometricSupported = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityState();
  }

  Future<void> _loadSecurityState() async {
    final lock = await ref.read(pinServiceProvider).isAppLockEnabled();
    final bio = await ref.read(biometricServiceProvider).isBiometricAvailable();
    if (!mounted) return;
    setState(() {
      _appLockEnabled = lock;
      _biometricSupported = bio;
    });
  }

  Future<void> _editProfile(ProfileModel profile) async {
    final nameCtrl = TextEditingController(text: profile.displayName);
    final emailCtrl = TextEditingController(text: profile.email ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Local Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Display Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await ref.read(profileNotifierProvider.notifier).updateProfile(
            displayName: nameCtrl.text,
            email: emailCtrl.text,
          );
    }
  }

  Future<void> _pickProfilePhoto(ProfileModel profile) async {
    final perm =
        await ref.read(permissionServiceProvider).requestGalleryPermission();
    if (perm != MediaPermissionResult.granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo library permission denied.')),
      );
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      imageQuality: 85,
    );
    if (picked == null) return;

    await ref.read(profileNotifierProvider.notifier).updateProfile(
          displayName: profile.displayName,
          email: profile.email,
          profileImagePath: picked.path,
        );
  }

  Future<String?> _promptForNewPin({String title = 'Set App PIN'}) async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: pinCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                validator: FileValidators.validatePin,
                decoration: const InputDecoration(
                  labelText: 'Enter 4–6 digit PIN',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: confirmCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                validator: (v) {
                  if (v != pinCtrl.text) return 'PINs do not match.';
                  return null;
                },
                decoration: const InputDecoration(labelText: 'Confirm PIN'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(pinCtrl.text.trim());
              }
            },
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleAppLock(bool enable) async {
    final pinService = ref.read(pinServiceProvider);
    if (enable) {
      final hasPin = await pinService.hasPin();
      if (!hasPin) {
        final newPin = await _promptForNewPin(title: 'Create App Lock PIN');
        if (newPin == null) return;
        await pinService.setPin(newPin);
      }
      await pinService.setAppLockEnabled(true);
      setState(() => _appLockEnabled = true);
    } else {
      await pinService.setAppLockEnabled(false);
      await ref.read(settingsNotifierProvider.notifier).setBiometricEnabled(false);
      setState(() => _appLockEnabled = false);
    }
  }

  Future<void> _changePin() async {
    final newPin = await _promptForNewPin(title: 'Change App PIN');
    if (newPin == null) return;
    await ref.read(pinServiceProvider).setPin(newPin);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('App PIN updated.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileNotifierProvider);
    final settingsAsync = ref.watch(settingsNotifierProvider);
    final docsAsync = ref.watch(documentsProvider);
    final storageAsync = ref.watch(vaultStorageBytesProvider);

    final docCount = docsAsync.valueOrNull?.length ?? 0;
    final storageBytes = storageAsync.valueOrNull ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          profileAsync.when(
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => Card(child: ListTile(title: Text('Error: $e'))),
            data: (profile) {
              final hasPhoto = profile.profileImagePath != null &&
                  File(profile.profileImagePath!).existsSync();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _pickProfilePhoto(profile),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundImage: hasPhoto
                                  ? FileImage(File(profile.profileImagePath!))
                                  : null,
                              child: hasPhoto
                                  ? null
                                  : const Icon(Icons.person_rounded, size: 32),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.displayName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                if (profile.email != null)
                                  Text(
                                    profile.email!,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit Profile',
                            onPressed: () => _editProfile(profile),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatTile(
                            label: 'Documents',
                            value: '$docCount',
                          ),
                          _StatTile(
                            label: 'Encrypted Storage',
                            value: Formatters.fileSize(storageBytes),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          settingsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (settings) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark Theme'),
                    value: settings.darkMode,
                    onChanged: (v) => ref
                        .read(settingsNotifierProvider.notifier)
                        .setDarkMode(v),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Security',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.lock_outline_rounded),
                        title: const Text('App Lock (PIN)'),
                        subtitle: const Text('Require PIN to open PocketDocs'),
                        value: _appLockEnabled,
                        onChanged: _toggleAppLock,
                      ),
                      if (_appLockEnabled) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.pin_outlined),
                          title: const Text('Change App PIN'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: _changePin,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.fingerprint_rounded),
                          title: const Text('Biometric Authentication'),
                          subtitle: Text(
                            _biometricSupported
                                ? 'Use Face ID / Touch ID / Fingerprint'
                                : 'Biometrics not available on this device',
                          ),
                          value: settings.biometricEnabled,
                          onChanged: _biometricSupported
                              ? (v) => ref
                                  .read(settingsNotifierProvider.notifier)
                                  .setBiometricEnabled(v)
                              : null,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          secondary: const Icon(Icons.timer_outlined),
                          title: const Text('Auto-Lock After Inactivity'),
                          value: settings.autoLockEnabled,
                          onChanged: (v) => ref
                              .read(settingsNotifierProvider.notifier)
                              .setAutoLockEnabled(v),
                        ),
                        if (settings.autoLockEnabled) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.schedule_rounded),
                            title: const Text('Auto-Lock Timeout'),
                            trailing: DropdownButton<int>(
                              value: settings.autoLockDuration,
                              underline: const SizedBox.shrink(),
                              items: AppConstants.autoLockOptionsSeconds
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(
                                        Formatters.autoLockDuration(s),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  ref
                                      .read(settingsNotifierProvider.notifier)
                                      .setAutoLockDuration(v);
                                }
                              },
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Data & Information',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Clear Recent Activity'),
                  onTap: () async {
                    await ref.read(activityNotifierProvider.notifier).clearAll();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Recent activity cleared.')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Settings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/privacy'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About PocketDocs'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/about'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.verified_outlined),
                  title: Text('App Version'),
                  trailing: Text(AppConstants.appVersion),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
