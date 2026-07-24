import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/auth_text_field.dart';
import '../../core/widgets/gradient_button.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';

/// LoginScreen — email/password form wired to authProvider. Styled to
/// match the app's existing dark surface + gradient-button language
/// rather than a new visual system.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final success = await ref
        .read(authProvider.notifier)
        .login(_emailController.text.trim(), _passwordController.text);
    if (success && mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.huge),
              Text('Welcome Back', style: AppTypography.heroTitle.copyWith(fontSize: 28)),
              const SizedBox(height: AppSpacing.sm),
              Text('Sign in to continue to PlaceIt AI', style: AppTypography.body),
              const SizedBox(height: AppSpacing.xxxl),
              AuthTextField(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSpacing.lg),
              AuthTextField(
                label: 'Password',
                controller: _passwordController,
                obscureText: true,
              ),
              if (auth.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(auth.errorMessage!,
                    style: AppTypography.caption.copyWith(color: AppColors.danger)),
              ],
              const SizedBox(height: AppSpacing.xxl),
              auth.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GradientButton(label: 'Log In', onPressed: _submit),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: GestureDetector(
                  onTap: () => context.push(AppRoutes.signup),
                  child: Text.rich(
                    TextSpan(
                      text: "Don't have an account? ",
                      style: AppTypography.body,
                      children: [
                        TextSpan(
                          text: 'Sign Up',
                          style: AppTypography.body.copyWith(
                            color: AppColors.primaryLight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: TextButton(
                  onPressed: () => context.go(AppRoutes.home),
                  child: Text('Continue as Guest',
                      style: AppTypography.body.copyWith(color: AppColors.textTertiary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
