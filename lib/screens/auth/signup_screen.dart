import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/providers/auth_provider.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/utils/animated_toast.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/app_text_field.dart';
import 'package:ridetrack/widgets/animated_cta_button.dart';
import 'package:ridetrack/widgets/floating_shapes.dart';
import 'package:ridetrack/widgets/glass_card.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  void _showToast(BuildContext context, {required String message, bool isError = false}) {
    AnimatedToast.show(context, message: message, isError: isError);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup(BuildContext context) async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final nameError = name.isEmpty ? 'Full name is required' : null;
    final emailError = email.isEmpty ? 'Email is required' : null;
    final passwordError = password.isEmpty ? 'Password is required' : null;
    setState(() {
      _nameError = nameError;
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (nameError != null || emailError != null || passwordError != null) return;

    final auth = ref.read(authProvider.notifier);
    final user = await auth.signup(
      name: name,
      email: email,
      password: password,
    );

    if (!mounted) return;

    if (user == null) {
      final error = ref.read(authProvider).error ?? 'Signup failed';
      _showToast(
        context,
        message: error.replaceAll('Exception: ', ''),
        isError: true,
      );
      return;
    }

    _showToast(context, message: 'Account created successfully.');
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    Navigator.pushReplacementNamed(context, AppRoutes.passengerShell);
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
                                    'Create your account',
                                    style: Theme.of(context).textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Unlock real-time tracking instantly.',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 24),
                                  AppTextField(
                                    label: 'Full name',
                                    hint: 'Jamie Park',
                                    controller: _nameController,
                                    errorText: _nameError,
                                    onChanged: (_) {
                                      if (_nameError != null) {
                                        setState(() => _nameError = null);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 16),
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
                                  const SizedBox(height: 24),
                                  AnimatedCtaButton(
                                    child: PrimaryButton(
                                      label: authState.isLoading ? 'Creating...' : 'Create account',
                                      isLoading: authState.isLoading,
                                      onPressed: authState.isLoading
                                          ? null
                                          : () => _handleSignup(context),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text('Already have an account?'),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Log in'),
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
