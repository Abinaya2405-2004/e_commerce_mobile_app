import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/auth/auth_state.dart';
import 'olive_gradient_button.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final email = TextEditingController();
  final password = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool obscurePassword = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 8,
      shadowColor: colors.primary.withValues(alpha: 0.18),
      child: Padding(
        padding: EdgeInsets.all(
          AppTheme.responsiveExtent(context, AppTheme.authCardPadding),
        ),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: email,
                style: _inputTextStyle(context),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: _decoration(
                  context: context,
                  hint: 'Email Address',
                  icon: Icons.email_rounded,
                ),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              SizedBox(
                height: AppTheme.responsiveExtent(
                  context,
                  AppTheme.authSpacing,
                ),
              ),
              TextFormField(
                controller: password,
                style: _inputTextStyle(context),
                obscureText: obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                decoration: _decoration(
                  context: context,
                  hint: 'Password',
                  icon: Icons.lock_rounded,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
                    tooltip: obscurePassword
                        ? 'Show password'
                        : 'Hide password',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      size: AppTheme.responsiveExtent(context, 19),
                    ),
                  ),
                ),
                validator: (value) => value == null || value.length < 6
                    ? 'Minimum 6 characters'
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showPasswordResetInfo(context),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppTheme.responsiveExtent(context, 4),
                      vertical: AppTheme.responsiveExtent(context, 3),
                    ),
                    minimumSize: Size(
                      0,
                      AppTheme.responsiveExtent(context, 28),
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: AppTheme.responsiveFontSize(context, 11),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Forgot Password?'),
                ),
              ),
              SizedBox(height: AppTheme.responsiveExtent(context, 14)),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.error != null) ...[
                      Text(
                        state.error!,
                        style: TextStyle(
                          color: colors.error,
                          fontSize: AppTheme.responsiveFontSize(context, 13),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: AppTheme.responsiveExtent(context, 8)),
                    ],
                    OliveGradientButton(
                      label: 'Login',
                      isLoading: state is AuthLoading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle? _inputTextStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: AppTheme.responsiveFontSize(context, AppTheme.authInputSize),
      );

  InputDecoration _decoration({
    required BuildContext context,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: AppTheme.responsiveExtent(context, 19)),
      suffixIcon: suffix,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppTheme.responsiveExtent(context, 12),
        vertical: AppTheme.responsiveExtent(context, 11),
      ),
      prefixIconConstraints: BoxConstraints(
        minWidth: AppTheme.responsiveExtent(context, AppTheme.authFieldHeight),
        minHeight: AppTheme.responsiveExtent(context, AppTheme.authFieldHeight),
      ),
      suffixIconConstraints: BoxConstraints(
        minWidth: AppTheme.responsiveExtent(context, AppTheme.authFieldHeight),
        minHeight: AppTheme.responsiveExtent(context, AppTheme.authFieldHeight),
      ),
    );
  }

  void _submit() {
    if (!formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      LoginSubmitted(email: email.text, password: password.text),
    );
  }

  Future<void> _showPasswordResetInfo(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Forgot password?'),
        content: const Text('Password reset is not available yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
