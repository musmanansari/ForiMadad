import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'verify_email_screen.dart';
import '../../../shared/widgets/error_view.dart';
import '../../home/screens/home_shell.dart';
import '../providers/auth_providers.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

/// Root widget. Watches Firebase Auth state and:
/// - shows the branded Splash while the session is being resolved
///   (and for a short branding beat), then
/// - routes to HomeShell (signed in) or LoginScreen (signed out).
///
/// Signing out anywhere in the app automatically lands back on LoginScreen.
class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  bool _minSplashElapsed = false;

  @override
  void initState() {
    super.initState();
    // Keep the branded splash on screen for at least ~1.6s.
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _minSplashElapsed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<bool> authState = ref.watch(authStateProvider);

    final String stateKey;
    final Widget child;
    if (!_minSplashElapsed || authState.isLoading) {
      stateKey = 'splash';
      child = const SplashScreen();
    } else {
      child = authState.when(
        loading: () => const SplashScreen(),
        data: (bool signedIn) {
          if (!signedIn) return const LoginScreen();
          final bool verified = ref.watch(emailVerifiedProvider).value ?? false;
          return verified ? const HomeShell() : const VerifyEmailScreen();
        },
        error: (_, __) => ErrorView(
          message: 'Could not check your session.',
          onRetry: () => ref.invalidate(authStateProvider),
        ),
      );
      stateKey = authState.when(
        loading: () => 'splash',
        data: (bool signedIn) => signedIn ? 'home' : 'login',
        error: (_, __) => 'error',
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: KeyedSubtree(key: ValueKey<String>(stateKey), child: child),
    );
  }
}
