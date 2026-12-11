import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../data/repositories/auth_repository.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSending = false;
  String? _errorMessage;
  String? _successMessage;

  void _returnToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Login',
          onPressed: _returnToLogin,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Forgot Password?'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.contentMaxWidth,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(
                AppTheme.responsiveExtent(context, AppTheme.pagePadding),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      Container(
                        width: AppTheme.responsiveExtent(context, 68),
                        height: AppTheme.responsiveExtent(context, 68),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_reset_rounded,
                          size: AppTheme.responsiveExtent(context, 34),
                          color: colors.primary,
                        ),
                      ),
                      SizedBox(
                        height: AppTheme.responsiveExtent(context, 22),
                      ),
                      Text(
                        'Enter your registered email address to receive '
                        'password reset instructions.',
                        style: theme.textTheme.bodyLarge,
                      ),
                      SizedBox(
                        height: AppTheme.responsiveExtent(context, 24),
                      ),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'name@example.com',
                        ),
                        validator: _validateEmail,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (_errorMessage != null) ...[
                        SizedBox(
                          height: AppTheme.responsiveExtent(context, 14),
                        ),
                        _FeedbackMessage(
                          message: _errorMessage!,
                          color: colors.error,
                          background: colors.errorContainer,
                        ),
                      ],
                      if (_successMessage != null) ...[
                        SizedBox(
                          height: AppTheme.responsiveExtent(context, 14),
                        ),
                        _FeedbackMessage(
                          message: _successMessage!,
                          color: colors.primary,
                          background: colors.secondaryContainer,
                        ),
                      ],
                      SizedBox(
                        height: AppTheme.responsiveExtent(context, 22),
                      ),
                      FilledButton(
                        onPressed: _isSending ? null : _submit,
                        child: _isSending
                            ? SizedBox(
                                width: AppTheme.responsiveExtent(context, 20),
                                height: AppTheme.responsiveExtent(context, 20),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.onPrimary,
                                ),
                              )
                            : const Text('Send Reset Link'),
                      ),
                      SizedBox(
                        height: AppTheme.responsiveExtent(context, 8),
                      ),
                      TextButton(
                        onPressed: _returnToLogin,
                        child: const Text('Return to Login'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
        ? null
        : 'Enter a valid email address.';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSending = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      await context.read<AuthRepository>().sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _successMessage =
            'If an account exists for this email, reset instructions have '
            'been sent.';
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } on Exception {
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'We could not send reset instructions. Please try again later.',
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}

class _FeedbackMessage extends StatelessWidget {
  const _FeedbackMessage({
    required this.message,
    required this.color,
    required this.background,
  });

  final String message;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(AppTheme.responsiveExtent(context, 12)),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
    ),
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
    ),
  );
}
