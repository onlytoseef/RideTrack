import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/providers/auth_provider.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/utils/animated_toast.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/app_text_field.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;

  void _showToast(BuildContext context, {required String message, bool isError = false}) {
    AnimatedToast.show(context, message: message, isError: isError);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final emailError = email.isEmpty ? 'Email is required' : null;
    final passwordError = password.isEmpty ? 'Password is required' : null;
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;

    final auth = ref.read(authProvider.notifier);
    final user = await auth.login(email: email, password: password);

    if (!mounted) return;

    if (user == null) {
      final error = ref.read(authProvider).error ?? 'Login failed';
      _showToast(
        context,
        message: error.replaceAll('Exception: ', ''),
        isError: true,
      );
      return;
    }

    _showToast(context, message: 'Welcome back!');
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final route = switch (user.role) {
      'driver' => AppRoutes.driverShell,
      'admin' => AppRoutes.adminDashboard,
      _ => AppRoutes.passengerShell,
    };

    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    return Scaffold(
      body: Stack(
        children: [
          const FloatingShapes(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: AnimatedReveal(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Spacer(),
                            GlassCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back',
                                    style: Theme.of(context).textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Log in to ride smarter with live updates.',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 24),
                                  AppTextField(
                                    label: 'Email',
                                    hint: 'you@ridetrack.com',
                                    keyboardType: TextInputType.emailAddress,
                                    controller: _emailController,
                                    errorText: _emailError,
                                    onChanged: (_) {
                                      if (_emailError != null) {
                                        setState(() => _emailError = null);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  AppTextField(
                                    label: 'Password',
                                    hint: '********',
                                    obscureText: true,
                                    controller: _passwordController,
                                    errorText: _passwordError,
                                    onChanged: (_) {
                                      if (_passwordError != null) {
                                        setState(() => _passwordError = null);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  PrimaryButton(
                                    label: authState.isLoading ? 'Signing in...' : 'Login',
                                    isLoading: authState.isLoading,
                                    onPressed:
                                        authState.isLoading ? null : () => _handleLogin(context),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text('New to RideTrack?'),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pushNamed(context, AppRoutes.signup);
                                        },
                                        child: const Text('Create account'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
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
}
