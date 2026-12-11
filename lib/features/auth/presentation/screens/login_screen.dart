import 'package:flutter/material.dart';
import 'package:prop_crm/features/auth/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/utilities/extensions.dart';
import '../../../../core/utilities/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 24.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // Salon Logo Mark
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [context.appColors.primary, context.appColors.primaryDark],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: context.appColors.primary.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.content_cut_rounded,
                            size: 30,
                            color: context.appColors.textInverse,
                          ),
                          Positioned(
                            top: 14,
                            right: 14,
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              size: 12,
                              color: context.appColors.secondary.withValues(
                                alpha: 0.95,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Welcome Heading & Subtitle
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Welcome Back',
                          style: AppTypography.displayMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: context.appColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.emailLoginSubtitle,
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.appColors.textSecondary,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Email Field
                  AppTextField(
                    controller: _emailController,
                    label: AppStrings.emailLabel,
                    hint: AppStrings.emailHint,
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: context.appColors.textTertiary,
                      size: 20,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (val) =>
                        AppValidators.validateEmail(val, isRequired: true),
                  ),
                  const SizedBox(height: 18),

                  // Password Field
                  AppTextField(
                    controller: _passwordController,
                    label: AppStrings.passwordLabel,
                    hint: AppStrings.passwordHint,
                    obscureText: _obscurePassword,
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      color: context.appColors.textTertiary,
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: context.appColors.textTertiary,
                        size: 20,
                      ),
                      onPressed: _togglePasswordVisibility,
                    ),
                    textInputAction: TextInputAction.done,
                    // onSubmitted: (_) => _handleLogin(),
                    validator: AppValidators.validatePassword,
                  ),
                  const SizedBox(height: 10),

                  // Forgot Password Action
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.forgotPassword);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(
                        AppStrings.forgotPassword,
                        style: AppTypography.labelLarge.copyWith(
                          color: context.appColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Primary Sign In Button
                  AppButton(
                    text: AppStrings.signIn,
                    isLoading: _isLoading,

                    onPressed: () async {
                      FocusScope.of(context).unfocus();

                      if (!_formKey.currentState!.validate()) {
                        return;
                      }

                      setState(() => _isLoading = true);

                      try {
                        final authProvider = Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        );

                        final success = await authProvider.login(
                          _emailController.text.trim(),
                          _passwordController.text,
                        );

                        if (!context.mounted) return;

                        if (success) {
                          final nextRoute = authProvider.isProfileIncomplete
                              ? AppRoutes.completeProfile
                              : AppRoutes.mainNav;

                          Navigator.of(context).pushNamedAndRemoveUntil(
                            nextRoute,
                            (route) => false,
                          );
                        } else {
                          context.showErrorSnackBar(
                            authProvider.errorMessage ??
                                'Login failed. Please check your credentials.',
                          );
                        }
                      } catch (e, stackTrace) {
                        debugPrintStack(stackTrace: stackTrace);

                        if (!context.mounted) return;

                        context.showErrorSnackBar(
                          'Unable to log in. Please try again.',
                        );
                      } finally {
                        if (mounted) {
                          setState(() => _isLoading = false);
                        }
                      }
                    },
                  ),

                  const SizedBox(height: 28),

                  // Divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(color: context.appColors.border, thickness: 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0),
                        child: Text(
                          'or',
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: context.appColors.border, thickness: 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Sign Up Navigation Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.dontHaveAccount,
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.appColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.signup);
                        },
                        child: Text(
                          'Create Account',
                          style: AppTypography.titleSmall.copyWith(
                            color: context.appColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Subtle dev tip banner for prototype preview
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
