import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/theme/app_theme.dart';
import 'package:pocketdocs/core/widgets/pocketdocs_logo.dart';

/// App Lock screen supporting biometric authentication and PIN fallback.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final TextEditingController _pinController = TextEditingController();
  String? _errorText;
  bool _biometricTried = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    if (_biometricTried) return;
    _biometricTried = true;

    final settings = await ref.read(settingsNotifierProvider.future);
    if (!settings.biometricEnabled) return;

    final success = await ref.read(biometricServiceProvider).authenticate();
    if (success && mounted) {
      _unlock();
    }
  }

  Future<void> _verifyPin() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(() => _errorText = 'Enter your 4–6 digit PIN.');
      return;
    }

    final valid = await ref.read(pinServiceProvider).verifyPin(pin);
    if (!mounted) return;
    if (valid) {
      _unlock();
    } else {
      _pinController.clear();
      setState(() => _errorText = 'Incorrect PIN. Please try again.');
    }
  }

  void _unlock() {
    ref.read(appLockedProvider.notifier).state = false;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsNotifierProvider).valueOrNull;
    final biometricEnabled = settings?.biometricEnabled ?? false;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.royalBlueDark, Color(0xFF0F172A)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PocketDocsLogo(size: 72, onDark: true),
                      const SizedBox(height: 18),
                      const Text(
                        'Unlock ${AppConstants.appName}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Enter your PIN to access your local documents',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          letterSpacing: 8,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: '••••',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.12),
                          errorText: _errorText,
                        ),
                        onSubmitted: (_) => _verifyPin(),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _verifyPin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.royalBlueDark,
                          ),
                          child: const Text('Unlock'),
                        ),
                      ),
                      if (biometricEnabled) ...[
                        const SizedBox(height: 14),
                        TextButton.icon(
                          onPressed: () async {
                            final ok = await ref
                                .read(biometricServiceProvider)
                                .authenticate();
                            if (ok && mounted) _unlock();
                          },
                          icon: const Icon(
                            Icons.fingerprint_rounded,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Use Biometrics',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
